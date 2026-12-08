.PHONY: up down pause reprise test test-tout test-ingestion test-bootstrap test-dbt-garde bootstrap bootstrap-controles charger-bronze lire-bronze charger-referentiels-bronze charger-station-commune dbt charger-cog charger-filosofi mesure-referentiels collecte-run rehash-etats mesure-carburants

up:
	docker compose up -d --build

down:
	docker compose down

# Coupure normale : arrête les conteneurs sans les supprimer (métadonnées Airflow et volume conservés).
pause:
	docker compose stop

# Relance sans reconstruire ni supprimer, puis verdict (voir scripts/reprise.sh).
# Le bash de Git for Windows est déduit de git : depuis PowerShell, "bash" du PATH est le lanceur WSL.
GIT_BASH = "$(shell git --exec-path)/../../../bin/bash.exe"
reprise:
	$(GIT_BASH) scripts/reprise.sh

# make test : tests du conteneur. make test-tout : conteneur et hôte (bootstrap Databricks) = critère vert de J3.
test: test-ingestion

test-tout: test-ingestion test-bootstrap test-dbt-garde

# Garde des schémas dbt, sur l'hôte dans .venv-dbt : dbt parse (sans connexion, variables factices, .env non lu)
# puis contrôle du manifest. GARDE_PROJET_DIR vise une copie du projet (mutation hors dépôt).
test-dbt-garde:
	".venv-dbt/Scripts/python.exe" -m pytest -q -p no:cacheprovider dbt/garde

# Dans le conteneur. Les tests du bootstrap Databricks tournent sur l'hôte (make test-bootstrap) : databricks/ n'est pas monté.
# Base de métadonnées sqlite dédiée (/tmp du conteneur) : aucun test ne peut toucher la base Postgres airflow.
test-ingestion:
	docker compose exec -T -e AIRFLOW__DATABASE__SQL_ALCHEMY_CONN=sqlite:////tmp/airflow_tests.db -w /opt/airflow/project airflow python -m pytest -q -p no:cacheprovider --ignore=ingestion/tests/test_bootstrap_databricks.py ingestion quality

# Sur l'hôte, dans le venv .venv (Python 3.14.3) : python -m venv .venv puis .venv/Scripts/pip install -r requirements-databricks.txt
VENV_PYTHON = .venv/Scripts/python.exe
test-bootstrap:
	"$(VENV_PYTHON)" -m pytest -q -p no:cacheprovider ingestion/tests/test_bootstrap_databricks.py databricks/tests/test_grants_qlik.py qlik/tests/test_chargement_qvs.py

# Bootstrap Databricks, sur l'hôte. Les quatre variables DATABRICKS_* viennent de l'environnement du processus : pour ces deux
# cibles seulement, make inclut .env et exporte ces quatre noms (le script Python ne lit jamais de fichier).
#   make bootstrap-controles   variables, authentification, entrepôt prêt (aucune écriture)
#   make bootstrap             les trois contrôles, puis le SQL deux fois avec SHOW SCHEMAS avant, après le run 1 et le run 2
ifneq ($(filter bootstrap bootstrap-controles,$(MAKECMDGOALS)),)
-include .env
export DATABRICKS_HOST DATABRICKS_TOKEN DATABRICKS_CATALOG DATABRICKS_WAREHOUSE_ID
# Sortie en UTF-8 (sinon Python sous Windows écrit en cp1252 et les accents s'affichent mal dans un terminal ou un tube UTF-8).
export PYTHONUTF8 := 1
endif

bootstrap-controles:
	"$(VENV_PYTHON)" -m ingestion.bootstrap_databricks --controles

bootstrap:
	"$(VENV_PYTHON)" -m ingestion.bootstrap_databricks --executer

# Chargement du bronze Databricks par un conteneur jetable (SDK installé à la volée : voir scripts/charger_bronze.sh).
# Pour cette seule cible, make inclut .env et exporte les quatre noms DATABRICKS_* ; la recette ne cite aucune valeur
# (docker reçoit -e NOM sans valeur). MSYS_NO_PATHCONV évite la conversion des chemins de conteneur sous Git Bash.
#   make charger-bronze ARGS="--table prix_flux --max-fenetres 48 --max-appels 1"
# Lecture seule du bronze (total, min, max, doublons, plage), même mécanique : voir scripts/lire_bronze.sh.
#   make lire-bronze ARGS="--table toutes"
#   make lire-bronze ARGS="--table station_etat_flux --debut 2026-11-09T10:00:00+00:00 --fin 2026-11-09T11:00:00+00:00"
ifneq ($(filter charger-bronze lire-bronze charger-referentiels-bronze,$(MAKECMDGOALS)),)
-include .env
export DATABRICKS_HOST DATABRICKS_TOKEN DATABRICKS_CATALOG DATABRICKS_WAREHOUSE_ID
export PYTHONUTF8 := 1
export MSYS_NO_PATHCONV := 1
endif

charger-bronze:
	docker compose run --rm --no-deps -T -e DATABRICKS_HOST -e DATABRICKS_TOKEN -e DATABRICKS_CATALOG -e DATABRICKS_WAREHOUSE_ID -v ./scripts:/scripts:ro -w /opt/airflow/project airflow bash /scripts/charger_bronze.sh $(ARGS)

lire-bronze:
	docker compose run --rm --no-deps -T -e DATABRICKS_HOST -e DATABRICKS_TOKEN -e DATABRICKS_CATALOG -e DATABRICKS_WAREHOUSE_ID -v ./scripts:/scripts:ro -w /opt/airflow/project airflow bash /scripts/lire_bronze.sh $(ARGS)

# Référentiels vers carburant_bronze (remplacement complet par table, contrôle des comptes), même mécanique que charger-bronze :
# voir scripts/charger_referentiels_bronze.sh. ÉCRIT dans Databricks.
#   make charger-referentiels-bronze ARGS="--table toutes"      (ou une table : ref_cog_commune, ..., ref_station_commune)
charger-referentiels-bronze:
	docker compose run --rm --no-deps -T -e DATABRICKS_HOST -e DATABRICKS_TOKEN -e DATABRICKS_CATALOG -e DATABRICKS_WAREHOUSE_ID -v ./scripts:/scripts:ro -w /opt/airflow/project airflow bash /scripts/charger_referentiels_bronze.sh $(ARGS)

# dbt sur l'hôte, dans .venv-dbt (Python 3.12) : py -3.12 -m venv .venv-dbt puis .venv-dbt/Scripts/pip install -r requirements-dbt.txt
# Pour cette seule cible, make inclut .env et exporte les quatre DATABRICKS_* (lus par dbt/profiles.yml via env_var) ;
# DBT_PROFILES_DIR et DBT_PROJECT_DIR pointent sur dbt/. La recette ne cite aucune valeur.
#   make dbt ARGS="debug"
#   make dbt ARGS="build --select staging"      (jamais de run ni de build sans --select)
ifneq ($(filter dbt,$(MAKECMDGOALS)),)
-include .env
export DATABRICKS_HOST DATABRICKS_TOKEN DATABRICKS_CATALOG DATABRICKS_WAREHOUSE_ID
export PYTHONUTF8 := 1
export DBT_PROFILES_DIR := dbt
export DBT_PROJECT_DIR := dbt
endif

DBT = .venv-dbt/Scripts/dbt.exe
dbt:
	"$(DBT)" $(ARGS)

collecte-run:
	docker compose exec airflow airflow dags test collecte_flux

# Dans le conteneur airflow (Postgres n'est pas exposé sur l'hôte). Simulation par défaut :
#   make rehash-etats                   simulation, n'écrit rien
#   make rehash-etats ARGS=--confirmer  écrit le recalcul
rehash-etats:
	docker compose exec -w /opt/airflow/project airflow python -m ingestion.rehash $(ARGS)

# Référentiel COG 2026 : télécharge les 3 CSV de l'INSEE dans data/referentiels/cog/2026, valide (GX) puis charge ref_cog_*
# dans la base collecte (une transaction, rejouable sans effet). Dans le conteneur airflow.
charger-cog:
	docker compose exec -w /opt/airflow/project airflow python -m ingestion.referentiels cog --telecharger

# Filosofi 2023 (niveau de vie médian, taux de pauvreté, niveaux commune et arrondissement) : même principe, table ref_filosofi_commune.
charger-filosofi:
	docker compose exec -w /opt/airflow/project airflow python -m ingestion.referentiels filosofi --telecharger

# Rattachement station commune (com_arm_code du flux quotidien) : télécharge l'export dans data/referentiels/station_commune,
# valide (GX) puis remplace ref_station_commune dans la base collecte (une transaction). Dans le conteneur airflow. ÉCRIT dans Postgres.
charger-station-commune:
	docker compose exec -w /opt/airflow/project airflow python -m ingestion.ref_station_commune --telecharger

# Mesures sur les référentiels chargés (après make charger-cog et make charger-filosofi), lecture seule : couverture de Filosofi dans le COG.
mesure-referentiels:
	docker compose exec -w /opt/airflow/project airflow python -m ingestion.mesures_referentiels filosofi

# Mesures de la fiche carburants, dans le conteneur : make mesure-carburants M=m1 (m1 à m5, m8, m9, m10, avec m4b et m4c)
mesure-carburants:
	docker compose exec -w /opt/airflow/project airflow python -m ingestion.mesures_carburants $(M)
