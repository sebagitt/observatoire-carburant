"""Garde du script de chargement Qlik (H9).

Aucun secret ni hôte, une seule connexion nommée, lecture de carburant_gold seulement.
CHARGEMENT_QVS_FICHIER permet de pointer une copie mutée hors dépôt.
"""
import os
import re
from pathlib import Path

FICHIER_DEFAUT = Path(__file__).resolve().parents[1] / "chargement.qvs"
UUID = re.compile(r"[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}")


def _texte() -> str:
    chemin = Path(os.environ.get("CHARGEMENT_QVS_FICHIER", FICHIER_DEFAUT))
    return chemin.read_text(encoding="utf-8")


def test_aucun_secret():
    texte = _texte()
    assert UUID.search(texte) is None, "identifiant au format UUID dans le script"
    assert "://" not in texte, "URL dans le script"
    assert "databricks.com" not in texte.lower(), "hôte Databricks dans le script"


def test_connexion_nommee_seule():
    lignes = [l.strip() for l in _texte().splitlines() if "LIB CONNECT" in l.upper()]
    assert lignes == ["LIB CONNECT TO 'databricks_carburant_gold';"], (
        f"{len(lignes)} ligne(s) LIB CONNECT, forme attendue : connexion nommée seule"
    )


def test_lecture_gold_seule():
    schemas = set(re.findall(r"workspace\.(\w+)\.", _texte()))
    assert schemas == {"carburant_gold"}, f"schémas lus : {sorted(schemas)}"


def test_ruptures_filtrees_par_carburant_de_la_rupture():
    """Les mesures de rupture remplacent la sélection du carburant par celui de la rupture.

    Sans cela, RupturesTemporaires n'est reliée que par commune_code : sous gazole, Qlik compte
    les ruptures de tous carburants dans les communes qui vendent du gazole (2 984 au lieu de 267,
    mesurés le 09/12 sur le gold du 08/12, bloc R).
    """
    texte = _texte()
    for nom in ("vRupturesTemp", "vRupturesTempAge"):
        ligne = re.search(rf"^LET\s+{nom}\s*=.*$", texte, re.MULTILINE)
        assert ligne, f"{nom} absente du script"
        assert "rupture_carburant=p(carburant)" in ligne.group(0), f"{nom} : carburant de la rupture absent"
        assert re.search(r"[<,]\s*carburant=,", ligne.group(0)), f"{nom} : sélection du carburant non effacée"
        assert re.search(r"[<,]\s*jour=,", ligne.group(0)), f"{nom} : sélection du jour non effacée"
