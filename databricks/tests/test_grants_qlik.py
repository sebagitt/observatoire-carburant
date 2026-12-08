"""Garde du fichier des droits de qlik-lecture.

Aucun Application ID en clair, et seulement les trois droits de lecture sur carburant_gold.
GRANTS_QLIK_FICHIER permet de pointer une copie mutée hors dépôt.
"""
import os
import re
from pathlib import Path

FICHIER_DEFAUT = Path(__file__).resolve().parents[1] / "grants_qlik_lecture.sql"
UUID = re.compile(r"[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}")
ATTENDUS = {
    "GRANT USE CATALOG ON CATALOG workspace TO `<QLIK_APPLICATION_ID>`;",
    "GRANT USE SCHEMA ON SCHEMA workspace.carburant_gold TO `<QLIK_APPLICATION_ID>`;",
    "GRANT SELECT ON SCHEMA workspace.carburant_gold TO `<QLIK_APPLICATION_ID>`;",
}


def _texte() -> str:
    chemin = Path(os.environ.get("GRANTS_QLIK_FICHIER", FICHIER_DEFAUT))
    return chemin.read_text(encoding="utf-8")


def test_aucun_uuid():
    trouves = UUID.findall(_texte())
    assert trouves == [], f"{len(trouves)} identifiant(s) au format UUID dans le fichier"


def test_grants_exacts():
    grants = [l.strip() for l in _texte().splitlines() if l.strip().upper().startswith("GRANT")]
    assert len(grants) == 3, f"{len(grants)} GRANT au lieu de 3"
    assert set(grants) == ATTENDUS, f"GRANT inattendus : {sorted(set(grants) - ATTENDUS)}"
