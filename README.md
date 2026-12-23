# Observatoire du carburant

Pipeline analytique des prix des carburants en France et de leur poids selon les territoires.

[![CI](https://github.com/sebagitt/observatoire-carburant/actions/workflows/ci.yml/badge.svg)](https://github.com/sebagitt/observatoire-carburant/actions/workflows/ci.yml)
[![dbt docs](https://github.com/sebagitt/observatoire-carburant/actions/workflows/dbt_docs.yml/badge.svg)](https://sebagitt.github.io/observatoire-carburant/)
[![Python 3.12](https://img.shields.io/badge/Python-3.12-blue)](https://www.python.org/)
[![dbt 1.12](https://img.shields.io/badge/dbt-1.12-orange)](https://docs.getdbt.com/)
[![Airflow 3.0](https://img.shields.io/badge/Airflow-3.0-green)](https://airflow.apache.org/)
[![PostgreSQL 16](https://img.shields.io/badge/PostgreSQL-16-336791)](https://www.postgresql.org/)
[![Great Expectations 1.24](https://img.shields.io/badge/Great%20Expectations-1.24-ff6310)](https://greatexpectations.io/)
[![Databricks](https://img.shields.io/badge/Databricks-Free%20Edition-red)](https://www.databricks.com/)
[![Qlik Cloud](https://img.shields.io/badge/Qlik-Cloud-009845)](https://www.qlik.com/)

> Combien coûte un plein près de chez soi, pèse-t-il plus lourd dans les territoires modestes,
> et où changer de station fait-il vraiment économiser ?

**État au 23/12/2026 : collecte arrêtée, données figées.** Historique du 23/10/2026 au 22/12/2026, soit 35 jours exploitables sur 61.

## Contexte

L'État publie en open data les prix pratiqués par les stations-service. Le flux donne l'état du moment, pas l'historique ni la lecture territoriale. Ce projet personnel collecte ce flux, garde chaque changement, le croise avec le niveau de vie publié par l'Insee et restitue le tout dans un tableau de bord lisible par des non-spécialistes.

## Architecture

Le pipeline suit une architecture médaillon hébergée sur Databricks Free Edition. PostgreSQL sert de journal de collecte en amont.

```mermaid
flowchart LR
    A[Flux open data<br/>toutes les 15 min] --> B[Airflow]
    B --> C{Great Expectations}
    C -->|lot valide| D[(PostgreSQL<br/>collecte)]
    I[Insee : COG 2026<br/>et Filosofi 2023] --> D
    D -->|chaque jour, 12:20 UTC| E[(Databricks<br/>carburant_bronze)]
    E --> F[dbt<br/>carburant_silver]
    F --> G[dbt<br/>carburant_gold]
    G --> H[Qlik Cloud]
```

- **Collecte** : seuls les changements de prix et d'état sont écrits. Un lot invalide est refusé avant écriture.
- **Chargement** : fenêtres d'une heure et curseur par table, rejouables sans doublon.
- **Transformation** : dbt démarre dès que le bronze est contrôlé, grâce à un Asset Airflow.
- **Restitution** : Qlik lit `carburant_gold` avec une identité dédiée, en lecture seule ([droits](databricks/grants_qlik_lecture.sql)).

## Stack technique

| Composant | Outil | Version |
|-----------|-------|---------|
| Orchestration | Apache Airflow (Docker) | 3.0.6 |
| Base de collecte | PostgreSQL | 16 |
| Qualité des lots | Great Expectations | 1.24.1 |
| Entrepôt | Databricks, Unity Catalog, Delta Lake | Free Edition |
| Transformation | dbt Core + dbt-databricks | 1.12.6 / 1.13.0 |
| CI/CD | GitHub Actions | - |
| Tableau de bord | Qlik Cloud Analytics | essai de 30 jours |
| Environnement | VSCode + Claude Code | - |

## Sources de données

| Source | Description | Fréquence de publication | Volume au 23/12/2026 |
|--------|-------------|--------------------------|--------|
| [Prix des carburants, flux instantané](https://data.economie.gouv.fr/explore/dataset/prix-des-carburants-en-france-flux-instantane-v2/) | Prix, ruptures et services par station | Continue, lue toutes les 15 min | 684 651 versions de prix, 57 691 états de station |
| [Prix des carburants, flux quotidien](https://data.economie.gouv.fr/explore/dataset/prix-carburants-quotidien/) | Code commune de chaque station | Quotidienne, chargée à la main | 9 952 stations |
| [Insee, COG 2026](https://www.insee.fr/fr/information/8740222) | Communes, départements, régions | Annuelle | 37 496 lignes de communes |
| [Insee, Filosofi 2023](https://www.insee.fr/fr/statistiques/8984752) | Niveau de vie médian par commune | Annuelle | 34 813 lignes |

Structure, licence et pièges de chaque source : [fiches source](docs/fiches-source/).

## Modèles dbt

Le projet compte 16 modèles. La chaîne quotidienne en reconstruit 6, avec 55 tests de données et 25 tests unitaires.

**Staging (Silver)** : 7 vues, une par table source. Typage, renommage, clés et extraction du JSON.

**Intermediate (Silver)** : 3 vues. Rattachement des stations aux communes, observations de rupture, prix de station à midi.

**Marts (Gold)**, publics et sous contract :

| Modèle | Grain | Lignes au 23/12/2026 | Description |
|--------|-------|--------|-------------|
| fct_prix | station x carburant x version de prix | 684 651 | Historique des prix avec dates de validité |
| fct_ruptures | station x carburant x début de rupture | 54 178 | Ruptures temporaires et définitives |
| dim_station | station x version | 11 955 | Historique des attributs de station (SCD2) |
| dim_commune | commune ou arrondissement | 34 920 | Géographie et niveau de vie |
| mart_prix_commune_jour | commune x carburant x jour | 728 397 | Médiane, minimum et maximum |
| mart_prix_territoire_jour | territoire x carburant x jour | 22 781 | France, région, département : médiane et déciles |

Trois choix structurants :

- **Médianes calculées dans dbt, jamais dans Qlik.** La médiane de médianes n'est pas une médiane : chaque niveau part des prix des stations.
- **Prix relevé à midi, heure de Paris.** Un jour est retenu si deux passages encadrent midi à 30 minutes au plus. Un jour manquant reste absent, il n'est pas interpolé.
- **Seuil de publication.** Un territoire de moins de 5 stations n'est pas affiché.

Documentation et lignage : [dbt docs](https://sebagitt.github.io/observatoire-carburant/), publiée sur GitHub Pages.

**Lignage des 16 modèles.** Gris : staging (7 vues). Vert clair : intermediate (3 vues). Vert foncé : marts (6 tables publiques, sous contract). Tests et sources masqués.

```mermaid
%%{init: {'theme': 'neutral'}}%%
flowchart LR
    s1[stg_insee__cog_regions]
    s2[stg_insee__cog_departements]
    s3[stg_insee__filosofi_communes]
    s4[stg_insee__cog_communes]
    s5[stg_carburants__station_communes]
    s6[stg_carburants__station_etats]
    s7[stg_carburants__prix]
    i1[int_stations__commune]
    i2[int_ruptures__observations]
    i3[int_prix__station_jour]
    f1[fct_ruptures]
    f2[fct_prix]
    d1[dim_commune]
    d2[dim_station]
    m1[mart_prix_commune_jour]
    m2[mart_prix_territoire_jour]
    s6 --> i2
    s6 --> f1
    i2 --> f1
    s6 --> i1
    s5 --> i1
    s4 --> i1
    i1 --> f1
    i1 --> f2
    s7 --> f2
    f1 --> i3
    f2 --> i3
    s4 --> d1
    s1 --> d1
    s2 --> d1
    s3 --> d1
    i3 --> m1
    i3 --> m2
    d1 --> m1
    d1 --> m2
    s6 --> d2
    classDef stg fill:#eeeeee,color:#222222,stroke:#999999
    classDef inter fill:#cfe8e5,color:#0b3b38,stroke:#0b5d57
    classDef mart fill:#0b5d57,color:#ffffff,stroke:#0b5d57
    class d1,d2,f1,f2,m1,m2 mart
    class s1,s2,s3,s4,s5,s6,s7 stg
    class i1,i2,i3 inter
```

## Orchestration

| DAG | Déclenchement | Description |
|-----|----------|-------------|
| collecte_flux | Toutes les 15 min | Extraction, validation Great Expectations, écriture dans PostgreSQL |
| chargement_bronze | 12:20 UTC chaque jour | Chargement incrémental vers Databricks, puis contrôle des doublons |
| transformation_dbt | Dès que `chargement_bronze` est contrôlé | `dbt build` des 6 modèles de la chaîne et de leurs tests |

## CI/CD

| Workflow | Déclencheur | Description |
|----------|-------------|-------------|
| [ci.yml](.github/workflows/ci.yml) | Push et PR sur main | 569 tests pytest : collecte (Airflow et PostgreSQL), bootstrap et droits, garde des schémas dbt |
| [dbt_docs.yml](.github/workflows/dbt_docs.yml) | Push sur main (dossier `dbt/`) | Génération et publication de dbt docs sur GitHub Pages |

La CI n'utilise aucun secret et ne se connecte pas à Databricks. Les tests de données et les tests unitaires dbt s'exécutent dans la chaîne quotidienne, pas dans la CI.

Les règles critiques sont aussi vérifiées par mutation : une ligne est altérée dans une copie du projet, et le test concerné doit passer au rouge.

## Tableau de bord Qlik

Trois pages connectées à `carburant_gold`. L'essai Qlik Cloud se termine fin décembre 2026 : les captures, le [script de chargement](qlik/chargement.qvs) et les [expressions des graphiques](qlik/expressions.md) en gardent la trace.

**Le prix du plein** : prix médian du jour, coût d'un plein de 50 L, variation sur 7 jours, carte et courbe.

![Page 1, le prix du plein](docs/images/page1_prix_du_plein.png)

**Territoires et pouvoir d'achat** : prix et niveau de vie par commune, économie possible par département, carte des ruptures.

![Page 2, territoires et pouvoir d'achat, France](docs/images/page2_territoires_france.png)

La même page filtrée sur une région :

![Page 2, territoires et pouvoir d'achat, une région](docs/images/page2_territoires_region.png)

**À propos des données** : fraîcheur, couverture, lignage et limites.

![Page 3, à propos des données](docs/images/page3_a_propos.png)

## Résultats

- **Le prix à la pompe ne suit pas le niveau de vie, mais son poids dans le budget, si.** Le 19/12/2026, la corrélation entre prix du gazole et niveau de vie médian était quasi nulle (0,05 sur 5 520 communes). Un plein de 50 L représentait 5,15 % du niveau de vie mensuel médian dans les communes les plus modestes (premier quintile), contre 3,79 % dans les plus aisées.
- **Changer de station peut compter.** Au 22/12/2026, l'écart atteint 18,68 € par plein de 50 L de gazole (Loir-et-Cher), entre les 10 % de stations les plus chères et les 10 % les moins chères d'un même département.
- **Le gazole** s'établit à 1,906 €/L en médiane au 22/12/2026, soit 95,30 € pour 50 L (-3,3 % sur 7 jours).
- **Beaucoup de ruptures « temporaires » encore ouvertes sont anciennes.** Au 30/11/2026, 58,5 % d'entre elles avaient commencé depuis 90 jours ou plus. Le tableau de bord met donc en avant celles de moins de 7 jours.

## Limites documentées

- **Collecte discontinue** : elle tournait sur un poste personnel, des jours manquent. En entreprise, un hébergement permanent supprimerait ce problème.
- **Pas de volumes de vente** : l'observatoire décrit des prix affichés, pas des dépenses réelles.
- **Poids du plein** : calcul par commune et non par ménage, pour un plein de 50 L par mois, un seul jour et un seul carburant.
- **Dates de validité** : dans `dim_station`, un changement survenu pendant un arrêt est daté du passage suivant.
- **Stations sans commune** : exclues des marts (couverture du rattachement : 99,8 % au 17/11/2026).

## Débogage et problèmes connus

**Collecte bloquée après un long arrêt**
Symptôme : la tâche `charger` de `collecte_flux` échoue à chaque passage après 69 h d'arrêt.
Cause : un garde-fou refuse les états quand plus de 30 % des stations ont changé, et la référence ne bouge plus tant qu'il bloque.
Solution : simuler l'écart, puis autoriser une seule écriture avec un seuil relevé (`max_part_changee`).

**Démarrage de l'entrepôt refusé**
Symptôme : `ErreurBootstrap ... (BadRequest, BAD_REQUEST)` dans `chargement_bronze`.
Cause : inconnue, côté Databricks Free Edition.
Solution : démarrer l'entrepôt depuis l'interface. Le curseur rattrape les fenêtres manquées au chargement suivant.

**Ruptures décalées d'une ou deux heures**
Symptôme : des ruptures commencent après leur première observation.
Cause : la source étiquette `+00:00` des heures exprimées en heure de Paris.
Solution : conversion explicite dans le staging, protégée par un test unitaire et un test de cohérence.

## Prochaines étapes

- Ajouter un agent text-to-SQL sur `carburant_gold` et comparer deux modèles de langage.
- Revoir le garde-fou des états pour qu'il se débloque seul après un long arrêt.
- Héberger la collecte en continu, ou la réduire à un passage quotidien par GitHub Actions.

## Structure du projet

```text
observatoire-carburant/
├── ingestion/             collecte, chargement vers Databricks, lancement de dbt
│   ├── sql/, sql_export/  tables PostgreSQL
│   └── tests/             tests pytest
├── quality/gx/            règles Great Expectations et leurs tests
├── airflow/               image Docker et 3 DAG
├── dbt/
│   ├── models/            staging (7), intermediate (3), marts (6)
│   ├── macros/, tests/    schémas exacts, tests singuliers
│   └── garde/             contrôle des schémas, des accès et des contracts
├── databricks/            schémas, volume et droits
├── qlik/                  script de chargement et son test, expressions
├── scripts/               reprise et chargements
├── docs/                  fiches source et captures
└── .github/workflows/     ci.yml, dbt_docs.yml
```

## Lancer le projet

Prérequis : Windows avec Git Bash, Docker Desktop, GNU Make, Python 3.12, un espace Databricks avec Unity Catalog. Les cibles `make` utilisent les chemins de venv de Windows.

```powershell
# Copier le modèle de variables, puis renseigner POSTGRES_PASSWORD et les quatre DATABRICKS_*
cp .env.example .env

# Environnements Python de l'hôte
py -3.12 -m venv .venv
.venv\Scripts\pip install -r requirements-databricks.txt
py -3.12 -m venv .venv-dbt
.venv-dbt\Scripts\pip install -r requirements-dbt.txt
make dbt ARGS="deps"

# Airflow et PostgreSQL (interface : http://127.0.0.1:8081)
make up

# Schémas et volume Databricks, puis référentiels
make bootstrap
make charger-cog
make charger-filosofi
make charger-station-commune
make charger-referentiels-bronze ARGS="--table toutes"

# Collecte et chargement
docker compose exec -T airflow airflow dags unpause collecte_flux
docker compose exec -T airflow airflow dags unpause chargement_bronze

# Après le premier chargement du bronze : vues de staging et référentiels, puis chaîne quotidienne
make dbt ARGS="build --select staging"
make dbt ARGS="build --select +dim_commune +int_stations__commune"
docker compose exec -T airflow airflow dags unpause transformation_dbt

# Tous les tests
make test-tout
```

Pour arrêter puis reprendre : `make pause` et `make reprise`. `make up` recrée les conteneurs, il ne sert qu'au premier démarrage ou à un changement de configuration.

## Sources et licences

- Prix des carburants : ministère de l'Économie, flux instantané v2 (Licence Ouverte 2.0, Etalab) et flux quotidien (Licence Ouverte, Etalab)
- Source : Insee, Code officiel géographique 2026
- Source : Insee, Filosofi 2023
