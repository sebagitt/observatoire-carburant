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
