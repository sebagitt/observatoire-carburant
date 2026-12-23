# HANDOFF : séance du 2026-12-23, chaîne du 23/12, README et CI, gel de l'ingestion
## 0. Mise à jour du 2026-12-23, ingestion gelée (à lire en premier)

Debrief : `docs/journal/J11.md` (section « 23/12 : chaîne du 23/12, README et CI, gel de l'ingestion »). Mesures : `docs/journal/J11_stop0/` (rapport `rapport_20261223.md`). Blocs précédents (0 du 22/12 devenu « 0 (22/12) », 0a à 0x) : `docs/HANDOFF_archive.md`, appelé « l'archive » dans ce fichier. Toutes les heures de ce fichier sont en UTC.

**Ingestion gelée depuis le 23/12 13:46** : `collecte_flux`, `chargement_bronze` et `transformation_dbt` en pause (`is_paused` True, aucun run en cours). Gold figé au jour max **2026-12-22** (35 jours exploitables sur 61, du 23/10 au 22/12). Ne réactiver aucun DAG sans décision de l'utilisateur : les chiffres du README et du deck changeraient.

### Journée du 23/12
- Reprise : pile arrêtée du 22/12 18:57 au 23/12 09:09 (14 h 12 min) ; identifiants égaux à la section 2 ; rejeu de `collecte_flux` de 19:00 à 09:09:25, 563 états changés sur 9 890 stations (5,69 %).
- Chaîne de 12:20 en success sans intervention : `chargement_bronze` de 12:20:00 à 12:21:31 (curseur 2026-12-22 10:00 vers 2026-12-23 10:00), `transformation_dbt` de 12:21:31 à 12:23:20, `PASS=86` ; bronze **684 651** et **57 691**, égaux aux attendus calculés par deux chemins, doublons 0.
- Gold relu de 12:25 à 12:29 : 11 comptes et 15 comptes territoriaux égaux aux attendus recalculés (`dim_station` 11 955, `fct_ruptures` 54 178, `fct_prix` 684 651, `mart_prix_commune_jour` 728 397 lignes et 35 jours, territoire 19 945 + 210 + 2 626) ; mesure 9c à 0 min (2026-12-23 09:45:01.042744).
- Qlik rechargé par l'utilisateur : Territoire 22 267, CommuneJour 728 397, CarburantJour 210, Commune 34 920, RupturesTemporaires 2 725 ; gazole 1,906 €/L, plein 95,30 €, -3,3 % sur 7 jours, écart max 18,68 € (Loir-et-Cher) : égaux aux attendus (relevé par l'utilisateur).
- `dim_station` +263 versions, dont 244 stations aux `services` NULL depuis le 23/10, remplis au passage de 09:09:32 (`automate_24_24` de false à true pour 236) ; cause : hypothèse d'un enrichissement côté source ; rien corrigé (`J11.md`, 23/12).
- README, `qlik/expressions.md`, `.github/workflows/ci.yml` et `dbt_docs.yml` : commits `f88734a`, `2a91ef4`, `8543d0b`, poussés à 13:41 ; CI (485, 79 et 5 passed) et dbt docs (GitHub Pages) en success. `docs/images/controles.png` (19/12) laissée hors suivi, volontairement.
- Gel : `airflow dags pause` des trois DAG à 13:46:44 ; dernier run `collecte_flux` `scheduled__2026-12-23T13:45` en success ; `pg_dump -Fc` `collecte_20261223T134719Z.dump` (22 092 840 octets, `db358c7a...ead6b06c`) et `airflow_20261223T134719Z.dump` (711 966 octets, `86e34e90...106c339c`), empreintes égales dans le conteneur et sur l'hôte, `pg_restore --list` code 0.
- Comptes finaux Postgres à 13:47:27 : `prix_flux` 687 106, `station_etat_flux` 57 936, `passage_flux` 1 311 ; curseurs au 2026-12-23 10:00 ; 2 455 prix et 245 états collectés après 10:00 hors du bronze.
- Mémoire d'airflow : maximum 2,727 Gio à 12:23:04 pendant le build dbt ; 2,469 Gio à 13:47.
- make test-tout : 569 (485 + 79 + 5), code 0, de 13:27:37 à 13:28:35.
- État du dépôt : origin/main à 8543d0b avant ce commit ; push prévu juste après ce commit, à vérifier par git ls-remote à la reprise.

## 1. Prochaine séance, ingestion gelée

### Ingestion gelée (depuis le 23/12 13:46)
- `collecte_flux`, `chargement_bronze` et `transformation_dbt` en pause. Bronze à 684 651 (`prix_flux`) et 57 691 (`station_etat_flux`), curseurs au 2026-12-23 10:00 ; gold figé au jour max 2026-12-22 (35 jours). Postgres arrêté à 687 106 prix et 57 936 états (dernier passage 2026-12-23 13:45:01).
- Ne réactiver aucun DAG sans décision de l'utilisateur : un `unpause` relance la collecte ou un chargement, et les chiffres du README et du deck changeraient.
- La règle des 48 h ne s'applique plus (aucune collecte, donc aucun garde-fou des 30 % à protéger). Les reprises sans séance ci-dessous sont suspendues.
- Démarrage de la pile pour les tests ou l'agent : `docker compose up -d --no-recreate`, et **non** `make reprise` (`scripts/reprise.sh` réactive `collecte_flux` s'il est en pause). Contrôle au démarrage : `docker compose exec -T airflow airflow dags list` montre `is_paused` True pour les trois DAG ; identifiants des conteneurs égaux à la section 2.
- Arrêt : `make pause` (jamais `docker compose down`).
- Sauvegardes du gel : `data/backups/collecte_20261223T134719Z.dump` et `airflow_20261223T134719Z.dump` (bloc 0).

### Prochaine séance
1. Démarrage par `docker compose up -d --no-recreate` si la pile est utile, contrôle des trois DAG en pause, `git ls-remote origin refs/heads/main` égal à HEAD.
2. Agent text-to-SQL sur `carburant_gold` (lecture seule ; comparer deux modèles de langage, README « Prochaines étapes »).

Deck de présentation (hors dépôt, artefact claude.ai) : valeurs du 23/12 (gold au 22/12) dans `J11.md` et `rapport_20261223.md`. Essai Qlik et secret OAuth de `qlik-lecture` jusqu'au 31/12.

### Prochain chargement du bronze (sans objet tant que l'ingestion est gelée)
- Curseurs actuels au 2026-12-23 10:00 pour les deux tables (bloc 0) ; bronze à 684 651 (`prix_flux`) et 57 691 (`station_etat_flux`) au 23/12 12:24.
- Borne de fin d'un chargement : heure pleine de (heure de départ moins 2 h), heure courante et non logical_date (`ingestion/fenetres.py`) ; départ à 12:20 : borne du jour à 10:00. Un rejeu à la reprise (run de 12:20 manqué pendant une pause) part au démarrage de la pile : borne = heure pleine du démarrage moins 2 h.
- Attendus, par table, au moment du chargement attendu : total lu (`make lire-bronze`) + COUNT Postgres sur [curseur lu dans `export_curseur`, borne[, calculés dans le shell ; jamais depuis un total ou une borne écrits la veille (`learnings.md`, 22/12). Contre-calcul conseillé : total de référence + COUNT depuis son ancienne borne.

### Après chaque chargement du bronze (sans objet tant que l'ingestion est gelée)
- Build automatique : `transformation_dbt`, déclenché par l'Asset `carburant_bronze` émis par `controler`, lance `dbt build --select dim_station fct_ruptures fct_prix int_prix__station_jour mart_prix_commune_jour mart_prix_territoire_jour` (6 modèles depuis le 01/12, 86 nœuds le 01/12 : 6 modèles, 55 tests de données, 25 unit tests ; parents en table et enfants ensemble ; un enfant reconstruit seul casse son `relationships`, J9).
- Build manuel (`make dbt ARGS="build --select dim_station fct_ruptures fct_prix int_prix__station_jour mart_prix_commune_jour mart_prix_territoire_jour"`) seulement en séance, et seulement si les deux tentatives de `transformation_dbt` ont échoué ; jamais entre 12:15 et la fin du run `chargement_bronze`, ni pendant un run de `transformation_dbt` (vérifier par `list-runs` : aucun running).
- Contrôle en séance : attendus recalculés (`docs/journal/J7_stop0/m4.sql` (`versions_dim_services_tries`), `docs/journal/J8_stop0/attendu_fct.sql` (`evenements`), `docs/journal/J9_stop0/attendu_fct.sql`, `attendu_mart.sql`) et relectures `docs/journal/J9_stop0/relu_*.sql`, par `make dbt ARGS="--quiet show --output json --limit 50 --inline ..."` (requête mise sur une ligne, sorties dans le scratchpad ; limite 50 depuis le 16/12 : `page1_controles.sql` et `ruptures_temporaires_par_carburant.sql` rendent 6 lignes, `jours_fenetres.sql` 12, tronquées par `--limit 5`). Comptes territoriaux : attendus `docs/journal/J11_stop0/attendu_territoire.sql` et `attendu_territoire_non_publiables.sql`, relus `docs/journal/J11_stop0/relu_territoire.sql` ; ces fichiers contiennent `ref('...')` : version sur une ligne passée par `tr "'" '"'` et entourée d'apostrophes dans `--inline '...'`.

### Reprises sans séance (suspendues depuis le gel du 23/12)

Gardées pour une réactivation décidée par l'utilisateur. Tant que l'ingestion est gelée : ni `make reprise`, ni règle des 48 h ; démarrage et contrôle en tête de cette section.

But : laisser la collecte tourner par périodes, sans aucune écriture à la main.

À chaque reprise, dans l'ordre :
1. `make reprise` ; identifiants des conteneurs égaux à la section 2 ; verdict EN ATTENTE normal au début, relancer au quart d'heure suivant.
2. `docker compose exec -T airflow airflow dags list-runs collecte_flux` : premier run en success. S'il échoue sur `charger` (garde-fou des 30 %) : ne rien faire, noter, prochaine séance.
3. `docker compose exec -T airflow airflow dags list-runs chargement_bronze` : le rejeu du dernier 12:20 part juste après la reprise ; noter success ou failed. Si failed : ne rien relancer.
4. `docker compose exec -T airflow airflow dags list-runs transformation_dbt` : noter success ou failed du dernier run. Si failed : ne rien relancer.
5. `docker stats --no-stream observatoire-carburant-airflow-1` : mémoire sous 3,5 Gio.
6. En fin de journée : `make pause` à une minute hors :00, :15, :30, :45.

Règles :
- Veille du poste coupée en permanence (powercfg /change standby-timeout-ac 0, valeur secteur relue à 0 le 11/12 par powercfg /query) : le PC n'est jamais mis en veille ; fin de séance : make pause, puis extinction. Valeur d'origine perdue le 10/12.
- Règle des 48 h (hors gel) : reprise au plus tard 48 h après un `make pause`, heure de la pause relevée par FinishedAt. Ne s'applique plus depuis le gel du 23/12. Pause du 20/12 au 22/12 : 38 h 37 min (bloc 0 (22/12) de l'archive).
- Si possible, pile en route à 12:20 UTC (13:20 à Paris) : seconde chance pour le chargement si le rejeu échoue.
- Aucune écriture à la main : ni `make charger-bronze`, ni `make dbt`, ni `tasks clear`. Un run de chargement reprend jusqu'à 3 appels de 48 fenêtres (déduit du code, non observé au-delà de 48).
- Hors gel, pas plus de 48 h sans reprise (garde-fou bloqué après 69 h le 12/11, passé après 42 h le 19/11 à 10,5 %). Une réactivation après le gel dépasse forcément 48 h : relire `learnings.md` (12/11) avant tout `unpause` de `collecte_flux`.
- Freshness en ERROR après une pause : attendue.
- Les trous de collecte retardent `debut_validite_ts` de `dim_station` (D8) : à écrire dans le guide et le README.

### Contrôles avant tout push (repris de l'ancienne section 1, point 7 ; CLAUDE.md y renvoie)

`git status -sb`, `git log origin/main..HEAD --oneline`, `git diff origin/main..HEAD --stat`, noms de fichiers sans `.env`, `data/`, `.venv`, `docs/journal`, `docs/guide`, `.dump`, `.zip`, aucun Co-Authored-By, chemin local, secret ni tiret cadratin, et `git show --stat --oneline -3` collé.

### Jours clos

J10 est clos : `ingestion/taches_dbt.py`, venv dbt dans l'image, DAG `transformation_dbt` déclenché par l'Asset `carburant_bronze`, airflow recréé le 26/11, premier build automatique PASS 61 et 11 comptes égaux aux attendus ; `make test-tout` 563.

J9 est clos : bornes de prix plausibles en variables, `fct_prix` (288 988 versions), `mart_prix_commune_jour` (224 961 lignes, 11 jours), tous deux publics sous contract ; règle de build en chaîne après chaque chargement ; `make test-tout` 540.

J8 est clos : 12 colonnes de rupture typées (heure de Paris convertie), `int_ruptures__observations`, `fct_ruptures`, contracts et accès `public` sur les trois marts, garde des accès ; `make test-tout` 540.

J7 est clos : garde nettoyée, filet de taux de non-NULL, `error_code` dans l'échec de démarrage de l'entrepôt, skill SCD2, `dim_station` historisée.

J6 est clos : référentiels au bronze, staging Insee, `dim_commune`, `int_stations__commune` ; couverture 99,777 % au-dessus du seuil de 99,27 % ; `make test-tout` 535.

J3 est clos : `make bootstrap` rejouable (deux passages, run 2 identique au run 1), COG et Filosofi chargés dans `collecte` avec GX, SIRENE en documentation seule (données en J8 si B-lite).

J4 est clos sur le correctif de `charger` (`4fa7b1f`), la purge confirmée par le contenu (écrite et testée, non branchée), les mutations de la purge et quatre tests ajoutés (`848b170`, `6f281bb`, `83b498a`, `05494b7`), et le test de transmission du jeton (`f35c605`). Le DAG de chargement vers Databricks n'est pas écrit : le critère initial de J4 n'est pas atteint, il est reporté en J5 par décision de l'utilisateur.

## 2. État (2026-12-23, ingestion gelée à 13:46 UTC ; dernière mesure : comptes Postgres et mémoire à 13:47 UTC)

- Mise à jour du 23/12 : conteneurs inchangés (identifiants ci-dessous), redémarrés le 23/12 par l'utilisateur (StartedAt 09:09:18 pour airflow, 09:09:12 pour postgres ; FinishedAt 2026-12-22 18:57:13 et 18:57:14) ; tests 569 (13:27:37 à 13:28:35 UTC, code 0) ; `chargement_bronze` `scheduled__2026-12-23T12:20` et `transformation_dbt` en success ; bronze à 684 651 et 57 691 lignes, curseurs au **2026-12-23 10:00** (mis à jour à 12:20:52 et 12:21:25) ; `carburant_gold` relu de 12:25 à 12:29 (comptes au bloc 0), jour max **2026-12-22**, 35 jours ; Qlik rechargé par l'utilisateur, valeurs égales aux attendus ; **trois DAG en pause depuis 13:46:44** (gel de l'ingestion) ; Postgres à 687 106 prix, 57 936 états, 1 311 passages ; sauvegardes `collecte_20261223T134719Z.dump` et `airflow_20261223T134719Z.dump` ; mémoire d'airflow maximum 2,727 Gio à 12:23:04 pendant le build dbt, 2,469 Gio à 13:47 ; `docs/images/controles.png` seule non suivie ; secret OAuth de `qlik-lecture` jusqu'au 31/12. Commits `f88734a`, `2a91ef4`, `8543d0b`, poussés (git ls-remote à 13:41:59). État du dépôt : origin/main à 8543d0b avant ce commit ; push prévu juste après ce commit, à vérifier par git ls-remote à la reprise.

- Mise à jour du 22/12 : aucune séance le 21/12 ; conteneurs inchangés (identifiants ci-dessous), redémarrés le 22/12 par l'utilisateur (StartedAt 07:38:26 pour airflow, 07:38:20 pour postgres ; FinishedAt 2026-12-20 17:01:18 et 17:01:18) ; pile arrêtée du 20/12 17:01 au 22/12 07:38 ; tests 569 (18:17:11 à 18:18:09 UTC, code 0) ; `chargement_bronze` `scheduled__2026-12-21T12:20` rejoué le 22/12 de 07:38 à 07:40 et `scheduled__2026-12-22T12:20` en success, `transformation_dbt` en success les deux fois ; bronze à 669 160 et 56 509 lignes, curseurs au **2026-12-22 10:00** (mis à jour à 12:20:29 et 12:20:40) ; `carburant_gold` relu de 18:09 à 18:13 (comptes au bloc 0 (22/12) de l'archive), jour max 2026-12-19 (20/12 et 21/12 non exploitables) ; Qlik non rechargé le 22/12 (dernier rechargement le 20/12) ; deck mis à jour hors dépôt (relevé par l'utilisateur) ; mémoire d'airflow maximum 2,737 Gio à 12:22:33 pendant le build dbt ; captures dans `docs/images/` non suivies ; secret OAuth de `qlik-lecture` jusqu'au 31/12. État du dépôt : origin/main à 076de60 au début de la séance ; push prévu juste après ce commit, à vérifier par git ls-remote à la reprise.

- Mise à jour du 20/12 : conteneurs inchangés (identifiants ci-dessous), redémarrés le 20/12 par l'utilisateur (StartedAt 11:55:49 pour airflow, 11:55:43 pour postgres ; FinishedAt 2026-12-19 16:37:18 et 16:37:19) ; pile arrêtée du 19/12 16:37 au 20/12 11:55, aucun run de 09:45 ; make test-tout non relancé (aucun code changé, dernier 569 le 19/12) ; `chargement_bronze` `scheduled__2026-12-20T12:20` et `transformation_dbt` en success ; bronze à 645 430 et 55 261 lignes, curseurs au 2026-12-20 10:00 (mis à jour à 12:20:46 et 12:21:10) ; `carburant_gold` relu de 12:25 à 12:27 (comptes au bloc 0a de l'archive), jour max 2026-12-19, gold arrêté au 19/12 16:30 ; Qlik rechargé vers 16:50 UTC sur le gold du 20/12 (relevé par l'utilisateur) : Reference 1, Territoire 21 633, CommuneJour 707 413, Commune 34 920, RupturesTemporaires 2 693, 0 clé synthétique, Finished successfully ; Territoire, CommuneJour et RupturesTemporaires égaux aux valeurs de S7. Valeurs des pages 1 et 2 non relevées ; mémoire d'airflow maximum 2,599 Gio à 12:22:49 pendant le build dbt ; captures dans `docs/images/` non suivies ; secret OAuth de `qlik-lecture` jusqu'au 31/12. Commit 076de60, poussé (git ls-remote le 22/12 à 08:13:28).

- Mise à jour du 19/12 : conteneurs inchangés (identifiants ci-dessous), redémarrés le 19/12 (StartedAt 08:34:20 pour airflow, 08:34:17 pour postgres ; FinishedAt 2026-12-18 16:48:29 et 16:48:29) ; tests 569 (12:56:36 à 12:57:35 UTC, code 0) ; entrepôt refusé de 08:58 à 12:46 (cause inconnue), démarré à la main dans l'interface à 13:01:59 (relevé par l'utilisateur) ; `chargement_bronze` `scheduled__2026-12-19T12:20` failed, rattrapé par `manual__2026-12-19T13:23:15...` (success) ; bronze à 644 696 et 55 143 lignes, curseurs au **2026-12-19 11:00** (mis à jour à 13:23:53 et 13:24:20) ; `carburant_gold` relu après 13:27 (comptes au bloc 0b de l'archive), jour max 2026-12-18 ; Qlik rechargé vers 15:15 (relevé par l'utilisateur) ; mémoire d'airflow maximum 2,671 Gio à 13:26:03 pendant le build dbt ; captures dans `docs/images/` non suivies ; secret OAuth de `qlik-lecture` jusqu'au 31/12. Commit 5725c9d, poussé (git ls-remote le 20/12 entre 11:58:33 et 11:58:58).

- Mise à jour du 18/12 : conteneurs inchangés (identifiants ci-dessous), redémarrés le 18/12 (StartedAt 07:12:33 pour airflow, 07:12:28 pour postgres ; FinishedAt 2026-12-17 16:28:21 et 16:28:21) ; tests 569 (12:47:02 à 12:47:40 UTC, code 0) ; bronze à 630 854 et 54 557 lignes, curseurs au 2026-12-18 10:00 (mis à jour à 12:20:51 et 12:21:20) ; `carburant_gold` relu de 12:24 à 12:27 (comptes au bloc 0c de l'archive), jour max 2026-12-17 ; mémoire d'airflow maximum 2,772 Gio à 12:22:10 pendant le build dbt (2,545 Gio juste après `make test-tout`) ; secret OAuth de `qlik-lecture` jusqu'au 31/12. Commit 240aaf9, poussé (git ls-remote le 19/12 à 08:58).

- Mise à jour du 17/12 : conteneurs inchangés (identifiants ci-dessous), redémarrés le 17/12 (StartedAt 07:30:17 pour airflow, 07:30:11 pour postgres ; FinishedAt 2026-12-16 18:17:43 et 18:17:43) ; tests 569 (12:47:01 à 12:47:55 UTC, code 0) ; bronze à 613 584 et 53 933 lignes, curseurs au 2026-12-17 10:00 (mis à jour à 12:20:55 et 12:21:28) ; `carburant_gold` relu de 12:24 à 12:29 (comptes au bloc 0d de l'archive), jour max 2026-12-16 ; mémoire d'airflow maximum 2,826 Gio à 12:23:13 pendant le build dbt (tests lancés après la fin de la boucle mémoire) ; secret OAuth de `qlik-lecture` jusqu'au 31/12. Commit e79dfbe, poussé (git ls-remote le 18/12 à 07:33).

- Mise à jour du 16/12 : conteneurs inchangés (identifiants ci-dessous), redémarrés le 16/12 (StartedAt 07:13:12 pour airflow, 07:13:06 pour postgres ; FinishedAt 2026-12-15 16:34:00 et 16:34:00) ; tests 569 (12:31 à 12:32 UTC, code 0) ; bronze à 596 866 et 53 158 lignes, curseurs au 2026-12-16 10:00 (mis à jour à 12:20:58 et 12:21:28) ; `carburant_gold` relu de 12:24 à 12:28 (comptes au bloc 0e de l'archive), jour max 2026-12-15 ; mémoire d'airflow maximum 2,855 Gio à 12:31:16 pendant `make test-tout` (2,84 Gio à 12:22:30 pendant le build dbt) ; secret OAuth de `qlik-lecture` jusqu'au 31/12. Commit 2fc94c6, poussé (git ls-remote le 17/12 à 08:10).

- Mise à jour du 15/12 : conteneurs inchangés (identifiants ci-dessous), redémarrés le 15/12 (StartedAt 06:52:28 pour airflow, 06:52:22 pour postgres ; FinishedAt 2026-12-14 15:37:43 et 15:37:44) ; tests 569 (12:31 UTC, tous verts) ; bronze à 580 205 et 52 270 lignes, curseurs au 2026-12-15 10:00 (mis à jour à 12:20:55 et 12:21:28) ; `carburant_gold` relu de 12:24 à 12:29 (comptes au bloc 0f de l'archive), jour max 2026-12-14 ; mémoire d'airflow maximum 2,855 Gio à 12:23:19 pendant le build dbt ; secret OAuth de `qlik-lecture` jusqu'au 31/12. Commit fd3690b, poussé (git ls-remote le 16/12 à 08:00).

- Mise à jour du 14/12 : conteneurs inchangés (identifiants ci-dessous) ; reprise du 13/12 par l'utilisateur (premier run 08:56:12, FinishedAt 2026-12-13 14:17:19 pour airflow, 14:17:20 pour postgres), redémarrés le 14/12 (StartedAt 06:57:32 pour airflow, 06:57:26 pour postgres) ; tests 569 (15:08 à 15:09 UTC, code 0) ; bronze à 561 961 et 50 965 lignes, curseurs au 2026-12-14 10:00 (mis à jour à 12:20:56 et 12:21:29) ; `carburant_gold` relu de 12:50 à 12:54 (comptes au bloc 0g de l'archive), jour max 2026-12-13 ; mémoire d'airflow maximum 2,881 Gio à 12:23:32 pendant le build dbt ; entrepôt refusé de 11:41 à 11:53 (cause inconnue) ; secret OAuth de `qlik-lecture` jusqu'au 31/12. Commit `de32fcc`, poussé (`git ls-remote` le 15/12 à 07:56).

- Mise à jour du 11/12 : conteneurs inchangés (identifiants ci-dessous), redémarrés le 11/12 (StartedAt 06:41:36 pour airflow, 06:41:30 pour postgres ; FinishedAt 2026-12-10 16:18:00 et 16:18:01) ; tests 569 (12:46 à 12:47 UTC, code 0) ; bronze à 535 758 et 49 290 lignes, curseurs au 2026-12-11 10:00 (relus à 12:24) ; `carburant_gold` relu de 12:25 à 12:28 (comptes au bloc 0h de l'archive) ; mémoire d'airflow maximum 2,727 Gio à 12:23:23 pendant le build dbt ; commit `1832cd0` ; veille du poste coupée en permanence ; secret OAuth de `qlik-lecture` jusqu'au 31/12.

- Mise à jour du 10/12 : conteneurs inchangés (identifiants ci-dessous), redémarrés le 10/12 (StartedAt 07:21:13 pour airflow, 07:21:07 pour postgres ; FinishedAt 2026-12-09 17:17:22 et 17:17:23) ; tests 569 (15:50 UTC, code 0) ; bronze à 518 020 et 48 542 lignes, curseurs au 2026-12-10 10:00 (relus à 13:40) ; `carburant_gold` relu de 13:40 à 13:43 (comptes au bloc 0i de l'archive) ; mémoire d'airflow maximum 2,654 Gio à 12:22:24 pendant le build dbt ; aucun commit de code ; secret OAuth de `qlik-lecture` jusqu'au 31/12.

- Mise à jour du 09/12 : conteneurs inchangés (identifiants ci-dessous), redémarrés le 09/12 (StartedAt 07:26:46 pour airflow, 07:26:40 pour postgres ; FinishedAt 2026-12-08 18:10:26 et 18:10:27) ; tests 569 (14:23 à 14:24 UTC, code 0 ; `make test-bootstrap` 79) ; bronze à 501 567 et 47 710 lignes, curseurs au 2026-12-09 10:00 (relus à 12:36) ; `carburant_gold` relu de 12:36 à 12:39 (comptes au bloc 0j de l'archive) ; mémoire d'airflow maximum 2,658 Gio à 12:23:11 pendant le build dbt ; commit `ea305fc` ; secret OAuth de `qlik-lecture` jusqu'au 31/12.

- Mise à jour du 08/12 : conteneurs inchangés (identifiants ci-dessous), redémarrés le 08/12 (StartedAt 07:24:11 pour airflow, 07:24:06 pour postgres ; FinishedAt 2026-12-07 16:54:30 et 16:54:31) ; tests 568 (17:33 à 17:34 UTC, code 0 ; `make test-bootstrap` 78) ; bronze à 483 325 et 46 691 lignes, curseurs au 2026-12-08 10:00 (relus à 12:55) ; `carburant_gold` relu de 12:56 à 12:58 (comptes au bloc 0k de l'archive) ; mémoire d'airflow pendant le build non relevée (2,394 Gio à 12:54:31) ; commits `6e8eb97`, `f7edb79`, `3ed741a`, `fa67844`, `8d1df47` ; `databricks/grants_qlik_lecture.sql` et `qlik/chargement.qvs` versionnés avec leurs gardes.

- Mise à jour du 07/12 : conteneurs inchangés (identifiants ci-dessous), redémarrés le 07/12 (StartedAt 08:09:35 pour airflow, 08:09:29 pour postgres ; FinishedAt 2026-12-06 16:13:59) ; tests 563 (16:48 à 16:49 UTC, code 0) ; bronze à 467 680 et 45 283 lignes, curseurs au 2026-12-07 10:00 (relus à 12:35) ; `carburant_gold` relu de 12:36 à 12:38 (comptes au bloc 0l de l'archive) ; mémoire d'airflow maximum relevé 2,695 Gio à 12:23:26 pendant le build dbt ; `chargement_bronze` failed les 02/12 et 03/12, rattrapé le 04/12 (72 fenêtres, relevé par l'utilisateur) ; principal de service `qlik-lecture` (Databricks SQL access seul, USE CATALOG sur `workspace`, USE SCHEMA et SELECT sur `workspace.carburant_gold`, Can use sur l'entrepôt ; secret OAuth, durée non relevée) et connexion Qlik `databricks_carburant_gold` (espace personnel) en place (relevé par l'utilisateur) ; essai Qlik jusque vers le 31/12 ; `make pause` non lancé par CC, état à relever par `docker ps -a` à la reprise.

- Mise à jour du 01/12 : conteneurs inchangés (identifiants ci-dessous), redémarrés le 01/12 (StartedAt 06:48:50 pour airflow, 06:48:44 pour postgres) ; tests 563 (16:03 à 16:04 UTC, code 0) ; bronze à 386 592 et 40 844 lignes, curseurs au 2026-12-01 10:00 (relus à 12:24) ; `carburant_gold` relu de 12:24 à 12:26 (comptes au bloc 0m de l'archive) ; `int_prix__station_jour` et `mart_prix_territoire_jour` dans la chaîne quotidienne ; mémoire d'airflow maximum relevé 2,734 Gio à 12:23:05 pendant le build dbt ; `make pause` prévu en fin de séance après le push, heure dans le rapport de fin de séance (à relever par `docker ps -a` à la reprise).
- Mise à jour du 30/11 : conteneurs inchangés (identifiants ci-dessous), redémarrés le 30/11 (StartedAt 06:21:54 pour airflow, 06:21:48 pour postgres) ; tests 563 (16:12 UTC, code 0) ; bronze à 369 307 et 39 311 lignes, curseurs au 2026-11-30 10:00 (relus à 15:26) ; `carburant_silver` : vue `int_prix__station_jour` en plus ; `carburant_gold` relu de 13:13 à 13:14 (comptes au bloc 0n de l'archive) ; `carburant_gold` : table `mart_prix_territoire_jour` en plus (16:11, 9 763 lignes, hors chaîne jusqu'à 5.3) ; mémoire d'airflow 2,34 Gio à la reprise, 2,36 Gio à 15:41, non relevée pendant les builds dbt.
- Mise à jour du 27/11 : conteneurs inchangés (identifiants ci-dessous), redémarrés le 27/11 (StartedAt 07:38:00 pour airflow, 07:37:54 pour postgres) ; tests 563 (13:23 UTC, code 0) ; bronze à 342 463 et 37 557 lignes, curseurs au 2026-11-27 10:00 ; `carburant_gold` relu de 13:19 à 13:22 (comptes au bloc 0o de l'archive) ; mémoire d'airflow maximum relevé 2,702 Gio pendant le build dbt.
- Mise à jour du 26/11 : airflow recréé à 11:01 (`4f3988e13a11...`, créé 2026-11-26T11:01:28Z, image `sha256:5875415f...` avec `/opt/dbt-venv` et `dbt/` monté en `ro`) ; postgres inchangé (`9b3b0a0f...`) ; ancienne image `sha256:3e865283...` (sans tag) gardée pour le retour arrière, suppression à décider ; DAG actifs : `collecte_flux`, `chargement_bronze`, `transformation_dbt` ; tests 563 (`make test` 485, `make test-bootstrap` 73, `make test-dbt-garde` 5 ; 12:56 UTC, code 0) ; bronze à 322 600 et 36 948 lignes, curseurs au 2026-11-26 10:00 ; `carburant_gold` relu à 12:25 (comptes au bloc 0p de l'archive) ; mémoire d'airflow 1,788 Gio à 11:02, maximum relevé 2,603 Gio pendant le build dbt.
- Mise à jour du 25/11 : image du service `observatoire-carburant-airflow` construite le 25/11 (`sha256:5875415f...`, 3,91 GB) ; tests 556 (25/11) ; détail au bloc 0q de l'archive.
- Collecte en marche (DAG `collecte_flux`, toutes les 15 minutes, `catchup=False`) ; runs de 14:00, 14:15 et 14:30 UTC le 17/11 en `success`. `chargement_bronze` actif (12:20 UTC chaque jour), run du 17/11 de 12:20 en `success` (12:20:00 à 12:21:31).
- Tests : `make test` (conteneur) 458, `make test-bootstrap` (hôte) 73, `make test-dbt-garde` (hôte, `.venv-dbt`) 4, soit **535** pour `make test-tout` (17/11 14:31 UTC, code retour 0).
- Dépôt : `origin/main` à `052cbb1` au début de la séance du 24/11 ; commits du 24/11 listés au bloc 0r de l'archive ; push prévu juste après ce commit, à vérifier par `git ls-remote` à la reprise.
- Mise à jour du 24/11 : tests 540 ; `carburant_gold` (comptes relus de 12:46 à 12:49 UTC) : tables `dim_commune` (34 920, non reconstruite le 24/11), `dim_station` (11 506), `fct_ruptures` (41 095), `fct_prix` (288 988), `mart_prix_commune_jour` (224 961) ; bronze à 288 988 et 35 461 lignes (14:01 UTC), curseurs au 2026-11-24 10:00 ; détail au bloc 0r de l'archive.
- Mise à jour du 23/11 : tests 540 (15:58 UTC) ; `carburant_gold` : tables `dim_commune` (34 920), `dim_station` (11 498), `fct_ruptures` (40 596) ; `carburant_silver` : vue `int_ruptures__observations` en plus ; détail au bloc 0s de l'archive.
- Mise à jour du 19/11 : tests 535 (17:31 UTC), bronze à 233 649 et 31 799 lignes (16:05 UTC), curseurs au 2026-11-19 10:00, détail au bloc 0t de l'archive ; le reste de cette section date du 17/11.
- dbt (24/11) : `carburant_silver` : 7 vues de staging, les vues `int_stations__commune` et `int_ruptures__observations` ; `carburant_gold` : les tables `dim_commune`, `dim_station`, `fct_ruptures`, `fct_prix` et `mart_prix_commune_jour`, publiques sous contract. Variables du projet : `cog_millesime`, `filosofi_millesime`, `prix_plausible_min` (0.5), `prix_plausible_max` (3.5), `ecart_midi_max_minutes` (30), `prix_age_max_jours` (90). Détail au bloc 0r de l'archive.
- Bronze : `prix_flux`, `station_etat_flux` et les 5 tables `ref_*` (SHOW TABLES du 17/11 à 10:48 UTC). SHOW SCHEMAS : 10 noms, inchangés le 17/11 (relus à 13:10 et 13:17 UTC).
- Lots Parquet : `charger` ne supprime plus ses fichiers (logique dans `ingestion/lots.py`). `purger_lots` (âge supérieur à 48 h ET prix par clé et états par station et hash retrouvés dans Postgres, confirmation écrite dans `purge_journal.jsonl`) **n'est branchée nulle part**. `data/lots` grossit (16:31 : 78 fichiers, 193 168 Kio ; les 48 fichiers du 09/11 pèsent 137 590 639 octets ; extrapolation, non mesurée sur 24 h : environ 550 Mo par jour). Les 20 lots d'avant le 09/11 (12 retrouvés par contenu dont 7 lots du 05/11 dont les états avaient été bloqués par le garde-fou, 8 du 23/10 avec une `maj` décalée de 2 h) ne sont ni rechargés ni purgés (décision de l'utilisateur).
- Tables de référence dans la base `collecte` : `ref_cog_commune` 37 496 lignes (millésime 2026), `ref_cog_departement` 101, `ref_cog_region` 18, `ref_filosofi_commune` 34 813 lignes (millésime 2023, 34 768 communes plus 45 arrondissements). Clé de `ref_filosofi_commune` : (`millesime`, `geo_object`, `codgeo`).
- Databricks (catalogue `workspace`) : schémas `carburant_bronze`, `carburant_silver`, `carburant_gold` et Volume `carburant_bronze.depot` créés le 06/11 ; dossier `referentiels/` du Volume (un Parquet par table et par chargement, les anciens restent : `ref_cog_region` en a deux). Les 7 schémas existants (`bronze`, `silver`, `gold`, `ci_silver`, `ci_gold`, `default`, `information_schema`) sont inchangés. Token valide jusqu'au 2027-06-17 (information de l'utilisateur).
- Airflow : `AIRFLOW__CORE__PARALLELISM=2` (commit `0695b7c`). Métadonnées sur la base Postgres `airflow` depuis le 16/11 13:05 UTC (historique des runs antérieur perdu, ancienne base sauvegardée).
- Pile EnergiScope : projet terminé et publié, ses 7 conteneurs sont à `restart=no` et arrêtés. `make reprise` avertit si une autre pile compose tourne.
- Sauvegardes (`data/backups`, ignoré par git) : `collecte_20261223T134719Z.dump` (22 092 840 octets) et `airflow_20261223T134719Z.dump` (711 966 octets), au gel du 23/12, empreintes au bloc 0 ; `collecte_20261126T100628Z.dump` (13 485 288 octets) et `airflow_20261126T100628Z.dump` (247 173 octets), avant la recréation du 26/11, empreintes au bloc 0p de l'archive ; `collecte_20261116T124713Z.dump` et `airflow_20261116T124713Z.dump` (avant la bascule du 16/11) ; `collecte_20261108T145530Z.dump` (6 974 655 octets, UTC), pris à l'arrêt propre du 08/11 ; `collecte_20261106T130019Z.dump` (avant la recréation d'airflow) ; `collecte_20261105T143645Z.dump`. Faire un `pg_dump` frais avant toute recréation.
- Pas d'hôte 24/7 : la collecte s'arrête avec le projet (jusqu'à J15 plus 7 jours), à écrire dans le README.
- Fiches : `docs/fiches-source/carburants.md` (section J6 du 17/11 : flux quotidien et `com_arm_code`), `cog.md`, `filosofi.md`, `sirene.md`.
- Journal de leçons : `docs/journal/learnings.md` (ignoré par git, 46 entrées au 27/11, cause étiquetée établie, hypothèse ou inconnue). Détail des jours : `docs/journal/J6.md`, `docs/journal/J5_dbt.md`, `docs/journal/J3.md`, `docs/journal/J4.md` et `docs/journal/J4_mutations_purge.md` (ignorés).
- Règles de pédagogie : section « Pédagogie et leçons » de `CLAUDE.md` (expliquer en une ou deux lignes les commandes qui modifient un état, entrée de trois lignes dans `learnings.md` après chaque correction comprise, recouper les messages qui citent des étapes déjà faites, aucun commit de `docs/fiches-source` sans accord).

### Identifiants des conteneurs (à comparer après `make pause` puis `make reprise`)

```text
observatoire-carburant-airflow-1   4f3988e13a11dd9b6d644020fe017181af637fa53806c3cfb5ee969921bed943   created 2026-11-26T11:01:28Z   image 5875415f2e64
observatoire-carburant-postgres-1  9b3b0a0f2f3f4fa44de11f957919be837b800d6054ded613a5631df8c1805c9d   created 2026-11-06T12:20:55Z   image 9e2cf6287f25
volume                             observatoire-carburant_pg_data
```
airflow recréé le 26/11 à 11:01 (avant : `f12be32bd7bc...`, recréé le 16/11, image `3e865283013c`) ; postgres inchangé depuis le 06/11. Commande : `docker inspect observatoire-carburant-airflow-1 observatoire-carburant-postgres-1 --format "{{.Name}} {{.Id}} {{.Image}} {{.State.StartedAt}}"` ; StartedAt montre un redémarrage, que l'identifiant ne montre pas. Si un identifiant change, un conteneur a été recréé : incident (métadonnées d'Airflow perdues, DAG en pause).

### Relevés de mémoire du conteneur airflow

Avant `parallelism=2` (05/11, 32 workers possibles) : 1,65 Gio à 12:45 après restart, 3,46 Gio à 14:36 (environ 0,95 Gio par heure), 5,23 Gio avant ce restart.

Après `parallelism=2` (workers corrigés : le script de relevé n'est pas compté) :

| Heure UTC | Mémoire | PIDS | Workers | Zombies |
|---|---|---|---|---|
| 06/11 13:01 | 2,088 Gio | 137 | 1 | 0 |
| 06/11 13:31 | 2,179 Gio | 139 | 2 | 0 |
| 06/11 13:48 | 2,089 Gio | 139 | 2 | 0 |
| 06/11 14:01 | 2,223 Gio | 139 | 2 | 0 |
| 06/11 14:31 | 2,248 Gio | 140 | 2 | 0 |
| 08/11 12:35 | 1,696 Gio | 135 | 0 | 0 |
| 08/11 13:05 | 2,110 Gio | 138 | 2 | 0 |
| 08/11 13:35 | 2,022 Gio | 139 | 2 | 0 |
| 08/11 14:05 | 2,082 Gio | 140 | 2 | 0 |
| 08/11 14:27 | 2,262 Gio | 140 | non recompté | non recompté |
| 16/11 12:37 | 2,321 Gio | non relevé | non relevé | non relevé |
| 16/11 13:31 | 2,424 Gio (conteneur recréé à 13:05) | non relevé | non relevé | non relevé |
| 16/11 13:56 | 2,288 Gio | 143 | non relevé | non relevé |
| 16/11 15:36 | 2,422 Gio | 142 | non relevé | non relevé |
| 17/11 10:02 | 2,35 Gio avant, 2,45 Gio après charger-station-commune | non relevé | non relevé | non relevé |
| 17/11 10:47 | 2,42 Gio (avant charger-referentiels-bronze) | non relevé | non relevé | non relevé |
| 17/11 10:48 | 2,453 Gio (après) | non relevé | non relevé | non relevé |
| 17/11 14:33 | 2,527 Gio | 141 | non relevé | non relevé |
| 26/11 09:22 | 2,255 Gio | 140 | non relevé | non relevé |
| 26/11 11:02 | 1,788 Gio (conteneur recréé à 11:01) | 135 | non relevé | non relevé |
| 26/11 11:20 | 2,014 Gio | 138 | non relevé | non relevé |
| 26/11 12:22 à 12:23 | maximum 2,603 Gio (build dbt, 4 relevés) | non relevé | non relevé | non relevé |
| 27/11 07:38 | 1,837 Gio (redémarré à 07:38) | 138 | non relevé | non relevé |
| 27/11 09:28 | 2,315 Gio | 141 | non relevé | non relevé |
| 27/11 12:20:36 | 2,502 Gio (chargement en cours) | 143 | non relevé | non relevé |
| 27/11 12:21:56 à 12:22:48 | maximum 2,702 Gio (build dbt, 3 relevés) | 213 | non relevé | non relevé |
| 27/11 12:23:13 | 2,424 Gio (après le build) | 141 | non relevé | non relevé |
| 01/12 06:48 (reprise) | 2,385 Gio à 08:16 (`make reprise`) | 141 | non relevé | non relevé |
| 01/12 10:05 | 2,315 Gio | non relevé | non relevé | non relevé |
| 01/12 12:19:33 à 12:27:26 | maximum 2,734 Gio à 12:23:05 (build dbt, 30 relevés ; premier et dernier 2,324 Gio) | 212 au maximum | non relevé | non relevé |
| 07/12 10:07:58 (reprise) | 2,245 Gio | 141 | non relevé | non relevé |
| 07/12 12:19:06 à 12:34:55 | maximum 2,695 Gio à 12:23:26 (build dbt, 53 relevés ; premier 2,323, dernier 2,325 Gio) | 215 au maximum | non relevé | non relevé |
| 09/12 07:31:55 (reprise) | 2,255 Gio | 139 | non relevé | non relevé |
| 09/12 12:18:02 à 12:35:56 | maximum 2,658 Gio à 12:23:11 (build dbt, 67 relevés ; premier 2,321, dernier 2,39 Gio) | 214 au maximum | non relevé | non relevé |

Critère provisoire : au moins 5 relevés sur 90 minutes ou plus, 2 workers au plus, pente sous 0,1 Gio par heure, alerte au-dessus de 3,5 Gio (jamais franchie, maximum relevé 2,734 Gio le 01/12 pendant le build dbt). Pente (moindres carrés) : **0,103 Gio par heure le 06/11 et 0,103 le 08/11** (13:05 à 14:27, 4 relevés, 82 minutes ; 0,233 avec le relevé de 12:35 pris avant que les workers existent, point biaisé) : le seuil de 0,1 n'est pas tenu, de très peu. Un worker pèse environ 200 Mio de RSS. Cause de la pente résiduelle : hypothèse, non cherchée.

## 3. Décisions d'architecture

- Logique dans `ingestion/` et `quality/gx/` (pytest), DAG mince dans `airflow/dags/`. `ingestion/` et `airflow/dags/` sont montés dans le conteneur : une édition cassée arrête la collecte. `ingestion/` hors `tests/` (dont `lots.py`) et `airflow/dags/` : écriture en fenêtre :01 à :14 de chaque quart d'heure, puis hors run en cours (`airflow dags list-runs collecte_flux`, aucun `running`) ; contrôler l'import, tester. `ingestion/tests/` : écriture hors :00, :15, :30, :45 et hors run en cours.
- Hash d'état canonique (listes triées, JSON dans les chaînes parsé). Garde-fou à 30 % de stations changées par passage : **il fonctionne** (le 05/11 il a bloqué un lot parce que la source avait réordonné `services`, l'empreinte l'ignore maintenant). `services` reste dans le modèle (SCD2 `dim_station` prévu par la spec).
- Pas d'unicité sur (station, hash) : une station peut revenir à un état déjà vu.
- `passage_flux` non exhaustif (écriture non bloquante). Couverture calculée sur l'union des `collecte_ts` de `prix_flux` et `passage_flux`.
- **Le flux instantané (JSON `etat` de `station_etat_flux`) ne contient aucun code INSEE** (mesure du 16/11 par `dbt show` : 33 clés, aucune de code commune ; seulement `cp`, `ville`, `code_departement`). **Tranché le 17/11 : `com_arm_code` du flux quotidien (option D)**, pas de jointure spatiale.
- `com_arm_code` du quotidien : **Paris, Lyon et Marseille sont codées par arrondissement** (131 stations sur 9 949 au 08/11, aucun des codes 75056, 69123, 13055) ; l'agrégation au niveau commune passe par `COMPARENT` du COG. 0 code sans correspondance dans le COG.
- Filosofi : `MED_SL` (niveau de vie médian) est l'indicateur principal (disponible pour 88,6 % des communes, 99,8 % des stations), `PR_MD60` (taux de pauvreté) un complément (15,1 % des communes, 77,2 % des stations), à confirmer en J6 et J7.
- Pas de table `ref_cog_mouvement` pour l'instant (décision du 08/11).
- Flux annuel : candidat de backfill (décision en J4 ou J5). Fuseau de `maj`, licence et complétude non vérifiés. Le XML de 359 Mo se parse en flux, jamais en mémoire dans le conteneur qui collecte.
- SIRENE : retiré du périmètre le 16/11.
- Mention de licence à reprendre dans le README : « Source : Insee, Code officiel géographique 2026 » et « Source : Insee, Filosofi 2023 » (conditions de la Licence Ouverte 2.0). Le README n'existe pas encore.
- Contours des communes reportés en J11 si Qlik en a besoin (spec J6).
- J6 (17/11) : rattachement des stations par `com_arm_code` du quotidien, rechargé à la main (`make charger-station-commune` puis `make charger-referentiels-bronze`) ; code COM ou ARM d'abord, parent d'un COMD ou d'un COMA ensuite (un code peut être COM et COMD) ; couverture en error sous 99,27 % (mesure 99,777 %, dénominateur : stations de `stg_carburants__station_etats`) ; freshness du rattachement sur `fichier_date`.
- Référentiels au bronze : remplacement complet par table (`CREATE OR REPLACE TABLE ... AS SELECT * FROM read_files`), un Parquet par chargement dans `referentiels/` du Volume ; `_rescued_data` gardée et testée en error.
- dbt : staging en vue privée (`carburant_silver`), intermediate en vue `protected` (`carburant_silver`), marts en table `protected` (`carburant_gold`), contracts et `public` en J8. `charge_ts` = heure du bronze dans tous les modèles. Millésimes par variables (`cog_millesime`, `filosofi_millesime`).
- dbt (16/11) : dbt Core 1.12.6 et dbt-databricks 1.13.0 sur l'hôte dans `.venv-dbt` (Python 3.12), séparé de `.venv` (3.14) et de l'image Airflow ; `dbt/profiles.yml` versionné en `env_var` seulement ; macro `generate_schema_name` (schéma personnalisé tel quel) ; staging en vue, privé, groupe `carburants`, dans `carburant_silver` ; tests rattachés à `carburant_silver` ; garde pytest des schémas sur le manifest (`dbt parse` sans connexion). Jamais de `dbt run` ni de `dbt build` sans `--select` ; `dbt ls` des schémas avant un premier run.
- **`dbt/logs/` et `dbt/target/` ne sont jamais affichés en brut ni collés** (`dbt.log` contient l'hôte et le `http_path`) : recherche ciblée, hôte, `http_path` et identifiant d'entrepôt masqués.
- Freshness des sources bronze sur `collecte_ts` (fraîcheur de la donnée, pas `_charge_ts`) : warn 28 h, error 52 h (calcul au bloc 0v de l'archive).
- Staging des états : coordonnées = clés `latitude` et `longitude` divisées par 100 000 (égales à `geom`, écart 0) ; ruptures, horaires et services gardés bruts (J7) ; `geom`, `services`, `horaires_jour` et les 12 clés de rupture par carburant non repris.
- Databricks : catalogue `workspace`, Volume `carburant_bronze.depot`, schémas `carburant_*`. Les schémas `bronze`, `silver`, `gold`, `ci_silver`, `ci_gold` et `default` appartiennent à un AUTRE projet (EnergiScope) : jamais touchés (test sur les noms qualifiés).
- Bootstrap : trois contrôles distincts (variables nommées, authentification dans un processus enfant tué après 30 s, entrepôt prêt par `SELECT 1` scruté au plus 5 fois), au plus 5 interrogations par requête, arrêt à la première erreur, aucune valeur sensible affichée. Un entrepôt serverless arrêté démarre à la première requête.
- Les quatre variables `DATABRICKS_HOST`, `DATABRICKS_TOKEN`, `DATABRICKS_CATALOG`, `DATABRICKS_WAREHOUSE_ID` sont lues dans l'environnement du processus (noms dans `.env.example`, valeurs dans `.env`). Pour `make bootstrap`, `make bootstrap-controles`, `make charger-bronze` et `make lire-bronze` seulement, make inclut `.env`. Dans le conteneur airflow, elles viennent de `environment:` du compose (`NOM: ${NOM}`).
- `charger` ne supprime plus ses Parquet (`4fa7b1f`) : un retry rejoue sans effet ; fichier absent sans confirmation au journal de purge : `LotAbsentError` qui nomme le lot, échec sans retry. Raison : `passage_flux` n'est pas exhaustif, il ne sert pas à déduire « déjà chargé ».
- Purge séparée, non branchée : lot de plus de 48 h ET contenu retrouvé dans Postgres (prix par clé, états par station et hash), confirmation écrite avant suppression, un lot non confirmé n'est jamais supprimé. Branchement à décider.
- Aucun rechargement ni purge des 20 lots d'avant le 09/11 (décision de l'utilisateur).
- Mutations : dans une copie hors dépôt, dans un conteneur jetable (`docker compose run --rm --no-deps ... bash -c`, `sh` est refusé par l'entrypoint d'Airflow), jamais dans le dossier monté ; `docker compose cp` vers le conteneur de collecte refusé (mémoire). Restauration prouvée par hash, identifiants des conteneurs et schémas `test_%` contrôlés avant et après.
- Chargement vers Databricks : DAG `chargement_bronze` (16/11), curseur par table dans `export_curseur`, `COPY INTO` avec liste exacte de fichiers, contrôle par fenêtre et lecture globale (`lire_bronze`). Recréation d'`airflow` faite le 16/11 (métadonnées sur Postgres `airflow`). Backfill du flux annuel non fait.
- Après le projet (décision du 24/11) : option A (arrêt à J15 + 7 jours, README daté) ; option B en complément possible (GitHub Actions quotidien : fichier quotidien, bronze, dbt build), à mesurer dans la spec de J15 ; option C (NAS) seulement si un NAS x86 avec au moins 8 Go est disponible, après la refonte du garde-fou des 30 %.

### Règles non négociables

- **`make reprise` ne recrée jamais un conteneur** : `docker compose up -d --no-recreate`. **`make up` (`up -d --build`) recrée** : il sert au premier démarrage ou à appliquer un changement de configuration, après un `pg_dump` frais et en connaissant la perte des métadonnées d'Airflow ; jamais pour reprendre après un `pause`. Preuve par les identifiants de conteneur avant et après.
- **`make collecte-run` écrit dans les vraies tables** (`airflow dags test collecte_flux`) : ce n'est pas un essai à blanc.
- Ne jamais lire ni afficher `.env`. Ne jamais afficher `DATABRICKS_HOST`, `DATABRICKS_TOKEN` ni l'identifiant d'entrepôt.
- Réponses, docs et commits en français. Jamais de tirets cadratin. Aucun Co-Authored-By.
- Commits conventionnels, petits, un sujet par commit, `git add` nominatif, `git diff --cached --stat` avant. Vérifier `git config user.email` = `737222+sebagitt@users.noreply.github.com`.
- Aucun secret dans le repo ni en sortie.
- Jamais `docker compose down -v` ni `down`. Jamais `make pause` avant la fin de séance.
- Pas de `make test` aux minutes :00, :15, :30, :45 (runs de collecte).
- **Pas de push sans accord** ; coller `git show --stat --oneline -3` avant. **Aucun commit ni push de `docs/fiches-source` sans accord explicite.**
- Avant d'exécuter un message qui cite des étapes déjà faites, recouper avec `git log` et l'état réel.
- Après une correction comprise : entrée de trois lignes dans `docs/journal/learnings.md`, cause étiquetée établie, hypothèse ou inconnue.
- Un test vert ne prouve pas qu'il protège une règle : pour les règles critiques, mutation d'une ligne dans une copie hors dépôt, le test doit passer au rouge (voir `docs/journal/J4.md`).
- Fin de journée : tests verts (`make test-tout`), debrief écrit, HANDOFF à jour, commit poussé (après accord).

## 4. Schémas

Base `collecte` (Postgres) :

```text
prix_flux(station_id BIGINT, carburant TEXT, maj TIMESTAMPTZ, prix NUMERIC(6,3), collecte_ts TIMESTAMPTZ)
  PK (station_id, carburant, maj), index sur collecte_ts, ON CONFLICT DO NOTHING

station_etat_flux(station_id BIGINT, collecte_ts TIMESTAMPTZ, etat_hash TEXT, etat JSONB)
  PK (station_id, collecte_ts)

passage_flux(collecte_ts, run_planifie, lignes_lues, lignes_inserees, etats_changes)
  une ligne par passage journalisé (non exhaustif)

ref_cog_commune(millesime, typecom, com, ... COMPARENT ...)  PK (millesime, typecom, com)  -- TYPECOM : COM, COMA, COMD, ARM
ref_cog_departement  PK (millesime, dep)      ref_cog_region  PK (millesime, reg)
ref_filosofi_commune(millesime, geo_object, codgeo, med_sl, med_sl_statut, med_sl_conf, pr_md60, pr_md60_statut, pr_md60_conf, charge_ts)
  PK (millesime, geo_object, codgeo) ; geo_object COM ou ARM
```

Databricks (catalogue `workspace`) : `carburant_bronze` (avec le Volume `depot`), `carburant_silver`, `carburant_gold`.

```text
carburant_bronze.prix_flux(station_id BIGINT, carburant STRING, maj TIMESTAMP, prix DECIMAL(6,3), collecte_ts TIMESTAMP,
                           _fichier_source STRING, _charge_ts TIMESTAMP)
carburant_bronze.station_etat_flux(station_id BIGINT, collecte_ts TIMESTAMP, etat_hash STRING, etat STRING (JSON, 33 clés),
                                   _fichier_source STRING, _charge_ts TIMESTAMP)
carburant_silver.stg_carburants__prix (vue) : prix_id, station_id, carburant, prix_maj_ts, prix_eur_litre DECIMAL(6,3),
                                   collecte_ts, fichier_source, charge_ts
carburant_silver.stg_carburants__station_etats (vue) : station_etat_id, station_id, collecte_ts, etat_hash, adresse, code_postal,
                                   ville, code_departement, departement_nom, code_region, region_nom, latitude DOUBLE,
                                   longitude DOUBLE, type_route_code, automate_24_24 BOOLEAN, horaires_json, services_json,
                                   ruptures_json, carburants_disponibles_json, carburants_indisponibles_json,
                                   carburants_rupture_definitive_liste, carburants_rupture_temporaire_liste,
                                   <carburant>_rupture_debut_ts TIMESTAMP et <carburant>_rupture_type STRING pour e10, e85,
                                   gazole, gplc, sp95, sp98 (12 colonnes, J8 ; début en heure de Paris converti en UTC),
                                   fichier_source, charge_ts
carburant_bronze.ref_cog_commune(millesime INT, typecom, com, reg, dep, ctcd, arr, tncc, ncc, nccenr, libelle, can, comparent STRING,
                                 charge_ts TIMESTAMP, _rescued_data STRING, _fichier_source STRING, _charge_ts TIMESTAMP)
carburant_bronze.ref_cog_departement(millesime INT, dep, reg, cheflieu, tncc, ncc, nccenr, libelle STRING, charge_ts TIMESTAMP,
                                     _rescued_data STRING, _fichier_source STRING, _charge_ts TIMESTAMP)
carburant_bronze.ref_cog_region(millesime INT, reg, cheflieu, tncc, ncc, nccenr, libelle STRING, charge_ts TIMESTAMP,
                                _rescued_data STRING, _fichier_source STRING, _charge_ts TIMESTAMP)
carburant_bronze.ref_filosofi_commune(millesime INT, geo_object STRING, codgeo STRING, med_sl DOUBLE, med_sl_statut STRING,
                                      med_sl_conf STRING, pr_md60 DOUBLE, pr_md60_statut STRING, pr_md60_conf STRING,
                                      charge_ts TIMESTAMP, _rescued_data STRING, _fichier_source STRING, _charge_ts TIMESTAMP)
carburant_bronze.ref_station_commune(station_id BIGINT, com_arm_code STRING, fichier_date DATE, charge_ts TIMESTAMP,
                                     _rescued_data STRING, _fichier_source STRING, _charge_ts TIMESTAMP)
  (charge_ts : heure Postgres ; _charge_ts : heure du bronze ; _rescued_data ajoutée par read_files, vide)
carburant_silver.stg_insee__cog_communes (vue) : commune_cle, cog_millesime, commune_code, commune_type, commune_parent_code,
                                   commune_nom, departement_code, region_code, postgres_charge_ts, charge_ts
carburant_silver.stg_insee__cog_departements (vue) : departement_code, departement_nom, region_code, cheflieu_commune_code,
                                   cog_millesime, postgres_charge_ts, charge_ts
carburant_silver.stg_insee__cog_regions (vue) : region_code, region_nom, cheflieu_commune_code, cog_millesime, postgres_charge_ts, charge_ts
carburant_silver.stg_insee__filosofi_communes (vue) : filosofi_cle, filosofi_millesime, geo_object, commune_code, med_sl, med_sl_statut,
                                   med_sl_conf, pr_md60, pr_md60_statut, pr_md60_conf, postgres_charge_ts, charge_ts
carburant_silver.stg_carburants__station_communes (vue) : station_id, commune_arm_code, fichier_date, postgres_charge_ts, charge_ts
carburant_silver.int_stations__commune (vue) : station_id, commune_arm_code, commune_code, rattachement_source,
                                   departement_code_flux, departement_code_cog
carburant_gold.dim_commune (table) : commune_code, commune_type, commune_nom, commune_parent_code, departement_code,
                                   departement_nom, region_code, region_nom, niveau_vie_median_eur, niveau_vie_median_statut,
                                   taux_pauvrete_pct, taux_pauvrete_statut, filosofi_millesime, cog_millesime
                                   (public, contract appliqué ; not_null : commune_code)
carburant_gold.dim_station (table, SCD2 par îlots, public, contract) : station_version_id STRING, station_id BIGINT,
                                   version_num BIGINT, adresse, code_postal, ville, code_departement, departement_nom,
                                   code_region, region_nom STRING, latitude, longitude DOUBLE, type_route_code STRING,
                                   automate_24_24 BOOLEAN, services ARRAY<STRING> (trié), debut_validite_ts TIMESTAMP,
                                   fin_validite_ts TIMESTAMP (NULL pour la courante), est_courante BOOLEAN, charge_ts TIMESTAMP
                                   grain (station_id, debut_validite_ts) ; not_null : station_version_id, station_id, debut_validite_ts
carburant_silver.int_ruptures__observations (vue, protected) : station_id BIGINT, collecte_ts TIMESTAMP, carburant STRING,
                                   rupture_debut_ts TIMESTAMP, rupture_type STRING
                                   une ligne par (station_id, collecte_ts, carburant) avec rupture présente
carburant_gold.fct_ruptures (table, public, contract) : rupture_id STRING, station_id BIGINT, carburant STRING,
                                   rupture_debut_ts TIMESTAMP, rupture_type STRING, premiere_observation_ts TIMESTAMP,
                                   derniere_observation_ts TIMESTAMP, fin_observee_ts TIMESTAMP, est_en_cours BOOLEAN,
                                   commune_code STRING
                                   grain (station_id, carburant, rupture_debut_ts) ; not_null : rupture_id, station_id,
                                   carburant, rupture_debut_ts, premiere_observation_ts
carburant_gold.fct_prix (table, public, contract) : prix_version_id STRING, station_id BIGINT, carburant STRING,
                                   prix_eur_litre DECIMAL(6,3), valide_depuis_ts TIMESTAMP, valide_jusqu_ts TIMESTAMP
                                   (NULL pour la dernière version), est_courant BOOLEAN, est_plausible BOOLEAN,
                                   premiere_observation_ts TIMESTAMP, commune_code STRING
                                   grain (station_id, carburant, valide_depuis_ts) = (station, carburant, maj) ; intervalles
                                   [valide_depuis_ts, valide_jusqu_ts[ sans chevauchement ni trou par (station_id, carburant) ;
                                   not_null : prix_version_id, station_id, carburant, valide_depuis_ts, premiere_observation_ts
carburant_gold.mart_prix_commune_jour (table, public, contract) : commune_code STRING, carburant STRING, jour DATE,
                                   nb_stations BIGINT, prix_median_eur DECIMAL(7,4), prix_min_eur DECIMAL(6,3),
                                   prix_max_eur DECIMAL(6,3), niveau_vie_median_eur DOUBLE
                                   grain (commune_code, carburant, jour) ; jour civil de Paris, prix en vigueur à 12:00 de Paris,
                                   jours exploitables seulement ; not_null : commune_code, carburant, jour, nb_stations
```

Base `collecte`, ajout du 17/11 : `ref_station_commune(station_id BIGINT PRIMARY KEY, com_arm_code TEXT, fichier_date DATE NOT NULL, charge_ts TIMESTAMPTZ NOT NULL DEFAULT now())`.

Fichiers de lots (hors base), dans `LOTS_DIR` (`/opt/airflow/data/lots` dans le conteneur, `data/lots` sur l'hôte) :

```text
prix_<horodatage>.parquet   (station_id, carburant, maj, prix)        horodatage = AAAAMMJJTHHMMSSZ en UTC
etat_<horodatage>.parquet   (station_id, etat_hash, etat)
purge_journal.jsonl         une ligne JSON par lot confirmé : lot, confirme, confirme_le, age_heures,
                            prix_lignes, prix_retrouvees, etats_lignes, etats_retrouves
                            (n'existe pas encore : la purge n'est pas branchée)
```

## 5. Commandes qui marchent

```text
make up                                  docker compose up -d --build (RECRÉE : premier démarrage ou changement de configuration, après pg_dump)
make pause                               docker compose stop (jamais avant la fin de séance)
make reprise                             up -d --no-recreate, unpause si besoin, 5 runs, comptes, 5 passages, autres piles, mémoire et PIDS, verdict (PAS pendant le gel : réactive collecte_flux)
docker compose up -d --no-recreate     démarrage pendant le gel : ne recrée rien, ne réactive aucun DAG
docker compose exec -T airflow airflow dags list   is_paused des trois DAG (True pendant le gel)
docker compose exec -T airflow airflow dags pause <dag>   met un DAG en pause (gel du 23/12 : les trois) ; unpause seulement sur décision
make test                                tests du conteneur (485 le 26/11), base de métadonnées sqlite dédiée
make test-bootstrap                      tests de l'hôte dans .venv : bootstrap Databricks, GRANT de qlik-lecture, script Qlik (79 depuis le 09/12)
make test-tout                           conteneur, hôte et garde dbt (569 le 09/12) : critère vert
make test-dbt-garde                      garde des schémas dbt (5), .venv-dbt, dbt parse sans connexion ni .env
make dbt ARGS="debug"                    dbt dans .venv-dbt (inclut .env pour cette cible, DBT_PROFILES_DIR et DBT_PROJECT_DIR sur dbt/)
make dbt ARGS="deps"                     installe dbt_utils 1.4.1 dans dbt/dbt_packages
make dbt ARGS="source freshness"         freshness de prix_flux, station_etat_flux, ref_station_commune (lecture seule)
make dbt ARGS="build --select staging"   ÉCRIT les 7 vues de staging puis teste (87 : PASS 86, WARN 1, le 17/11)
make dbt ARGS="build --select +dim_commune +int_stations__commune"   ÉCRIT staging Insee, dim_commune, int_stations__commune (92 : PASS 91, WARN 1)
make dbt ARGS="build --select dim_station fct_ruptures fct_prix int_prix__station_jour mart_prix_commune_jour mart_prix_territoire_jour"   ÉCRIT la chaîne à 6 modèles (seulement si les deux tentatives de transformation_dbt ont échoué), hors 12:15 jusqu'à la fin de chargement_bronze (01/12 : PASS 86 par transformation_dbt)
make dbt ARGS="test --select fct_prix,test_type:unit"   unit tests seuls, aucune table écrite (6 ; 7 pour mart_prix_commune_jour)
make charger-station-commune             télécharge le quotidien, GX, remplace ref_station_commune dans Postgres (9 952 le 17/11)
make charger-referentiels-bronze ARGS="--table toutes"   5 référentiels vers carburant_bronze (conteneur jetable), entre :02 et :08 ; --table T pour une seule
make dbt ARGS="ls --resource-type model --output json --output-keys unique_id schema access group"   schémas avant un run
make dbt ARGS="run-operation decrire_colonnes"   colonnes et types des tables du bronze (lecture seule, refuse hors carburant_*)
make dbt ARGS="show --output json --inline \"select ...\""   lecture ; $$ pour le $ des chemins JSON, pas de limit
make charger-cog                         télécharge, valide (GX), remplace le millésime 2026 : 37 496, 101 et 18 lignes
make charger-filosofi                    télécharge, valide (GX), remplace le millésime 2023 : 34 813 lignes
make mesure-referentiels                 Filosofi dans le COG par TYPECOM, valeurs vides, 7 communes annoncées
make mesure-carburants M=m1              m1 à m5, m8, m9, m10, avec m4b (rupture par type) et m4c
                                         m9 : codes commune du quotidien dans le COG ; m10 : stations avec MED_SL et PR_MD60 renseignés
make rehash-etats [ARGS=--confirmer]     simulation par défaut, écrit seulement avec --confirmer
make collecte-run                        airflow dags test collecte_flux (ÉCRIT dans les vraies tables)
make bootstrap-controles                 variables, authentification, entrepôt prêt (aucune écriture)
make bootstrap                           les trois contrôles, puis le SQL deux fois avec SHOW SCHEMAS / SHOW VOLUMES avant, après le run 1, après le run 2
docker compose exec -T airflow airflow dags list-runs collecte_flux     runs récents : aucun running avant d'écrire un fichier de test
git ls-remote origin refs/heads/main     tête réelle du dépôt distant (lecture seule), à recouper avec git status -sb
docker compose exec -T postgres sh -c 'psql -U "$POSTGRES_USER" -d collecte -At -c "SELECT ..."'   lecture de la base collecte (export_curseur : table_source, source, curseur, mis_a_jour ; prix_flux, station_etat_flux sur collecte_ts) ; sans -d, base airflow
make lire-bronze ARGS="--table toutes"   lecture seule du bronze : total, min, max, doublons ; --debut ISO --fin ISO pour une plage [debut, fin[
make charger-bronze ARGS="--table T --max-fenetres 48 --max-appels N"   chargement manuel (conteneur jetable), lancer entre :02 et :08
docker compose run --rm --no-deps -T airflow bash -c '/opt/dbt-venv/bin/dbt ...'   dbt en conteneur jetable (MSYS_NO_PATHCONV=1 sous Git Bash)
docker compose exec -T airflow bash -c '/opt/dbt-venv/bin/dbt --version; ls -ld /opt/airflow/dbt'   dbt du conteneur en marche (1.12.6, databricks 1.13.0)
docker compose exec -T airflow grep /opt/airflow/dbt /proc/mounts   montage du projet dbt : ro attendu
docker compose exec -T airflow airflow dags list-runs transformation_dbt   runs du build automatique (déclenchés par l'Asset carburant_bronze)
docker compose exec -T airflow airflow tasks states-for-dag-run transformation_dbt <run_id>   état et heures de la tâche construire
docker compose exec -T airflow ls -l /opt/airflow/simple_auth_manager_passwords.json.generated   mot de passe de l'interface : lire le fichier soi-même, jamais dans un rapport
```

Venv de l'hôte : `python -m venv .venv` puis `.venv/Scripts/pip install -r requirements-databricks.txt` (Python 3.14.3, versions épinglées).
Venv dbt : `py -3.12 -m venv .venv-dbt` puis `.venv-dbt/Scripts/pip install -r requirements-dbt.txt` (Python 3.12.10, versions épinglées).
Mutation dbt hors dépôt : copier `dbt/` sans `target`, `logs`, `garde` ; modèle : `make dbt DBT_PROJECT_DIR=<copie>/dbt ARGS="test --select <unit test>"` ; garde : `GARDE_PROJET_DIR=<copie>/dbt` puis `.venv-dbt/Scripts/python -m pytest dbt/garde`.

Reprise après un arrêt : `make reprise` (fonctionne sous PowerShell et Git Bash). Attendus : conteneurs `Running` sans `Recreate`, `is_paused : False`, 5 derniers runs, comptes, 5 derniers passages, « aucune autre pile compose en cours », mémoire sous 6 Gio, verdict. EN ATTENTE (dernier passage de plus de 20 minutes) est normal juste après la reprise : attendre le prochain quart d'heure et relancer. Après un arrêt long, le premier run peut déclencher le garde-fou des états. `KO : base injoignable` signifie que le dernier passage n'a pas pu être lu.

Sur Git Bash, préfixer `MSYS_NO_PATHCONV=1` pour les chemins de conteneur (par exemple `docker compose exec -w /opt/airflow/project`). Postgres n'est pas exposé sur l'hôte : tout passe par un conteneur. Les accents s'affichent mal dans la console Windows : `PYTHONUTF8=1` est posé dans les recettes concernées.

## 6. Erreurs résolues

- **Recréation involontaire le 2026-11-06 12:20:55 UTC** : un `make reprise` (avec `up -d` simple) lancé depuis PowerShell a détruit puis recréé `postgres` et `airflow`. Données conservées (volume `pg_data`), métadonnées d'Airflow perdues, run de 12:15 rejoué (passage en double à 12:21:19, 0 ligne). Cause **inconnue**. Correctif de précaution : `--no-recreate`.
- Garde-fou 30 % le 05/11 : il a **fonctionné** ; la source avait réordonné `services`. Correction : hash canonique et recalcul des hash stockés (13 460 lignes).
- `make reprise` sous PowerShell : `bash` du PATH est le lanceur WSL ; le Makefile utilise le bash de Git for Windows déduit de `git --exec-path`.
- `KO authentification` en une seconde : `TypeError` de mon code (`WorkspaceClient` n'accepte pas `http_timeout_seconds`, attribut de `Config`). Corrigé en TDD, test de la signature du vrai SDK.
- Mémoire d'Airflow : le `LocalExecutor` crée un worker par tâche jusqu'à `parallelism` (32) et ne les arrête jamais. Plafonné à 2.
- Fiche carburants : « aucun champ de fin » incomplet (`@fin` existe) ; « zéro y serait anormal » remplacé par des mesures de `passage_flux` (`2fce755`) ; types de rupture du flux annuel qui ne totalisent pas les éléments (42 sans type).
- Un message ancien exécuté par erreur (`928407d`, fiche modifiée sans accord) : corrigé, règle de recoupement dans `CLAUDE.md`.
- Un test collecté par erreur par pytest (`tester_...`) : renommé `controler_...`.
- `grep -P` échoue avec la locale : vérifier les caractères en Python.
- `charger` : `FileNotFoundError` au retry après un chargement terminé. Mécanisme **établi** (test rouge, lecture à `pd.read_parquet` après un `unlink`) ; déclencheur réel **hypothèse**, jamais observé. Correction : lots conservés, logique dans `ingestion/lots.py`, commit `4fa7b1f`.
- Tests de la purge : 4 mutants survivants sur 7 (M2, M1b, M3b, M4b) et un test (ligne 154 de `test_bootstrap_databricks.py`) qui ne prouvait pas la transmission du jeton. Un test par survivant, rouge sous la mutation puis vert (`83b498a`, `05494b7`, `848b170`, `6f281bb`, `f35c605`).
- `docker compose run ... sh` refusé par l'entrypoint d'Airflow (`invalid choice: 'sh'`) : utiliser `bash -c`.
- Comparaison d'arbre faussée par les `__pycache__` écrits dans la copie de mutation : exclure `__pycache__` et poser `PYTHONDONTWRITEBYTECODE=1`.
- Deux scripts d'attente lancés en double (`pkill` absent de ce shell) : tués par `kill` avant la mutation, aucune mutation en double.
- Journaux annoncés qui n'existaient pas : seul le cycle de test M3b a un journal complet ; M4b, M2, M1b et le test du jeton n'ont que les sorties collées dans le chat.

- J6 (17/11) : mutant G2 survivant (test qui n'attendait qu'un `ValueError` quelconque, il exige maintenant le message) ; `_rescued_data` inattendue après `read_files` (gardée et testée) ; ébauche TDD refusée par dbt tant qu'elle ne cite pas tous les `ref` donnés aux unit tests ; heures d'un rapport en heure locale (`date` sans `-u`), puis heures du matin converties à tort (voir `learnings.md`).

## 7. Points ouverts

- J11 : 19/12, refus du démarrage de l'entrepôt de 08:58 à 12:46 (`ErreurBootstrap`, BadRequest, BAD_REQUEST ; `chargement_bronze` de 12:20 failed, rattrapé par un run manuel), entrepôt démarré à la main dans l'interface à 13:01:59 : cause inconnue ; hypothèse : démarrage par API refusé, démarrage par l'interface accepté.
- J11 : 19/12, `airflow tasks clear chargement_bronze` en essai sur `scheduled__2026-12-19T12:20` (`charger`, `controler`) : « Nothing to clear. » au lieu de 2 task instances ; cause non analysée.
- J11 : S7 (complément du 16/12) : objet donné par l'utilisateur le 19/12, run failed `collecte_flux` `scheduled__2026-12-11T15:00` ; fait le 19/12 (bloc T, T1), cause établie (GX, 1 906 états sous `LIGNES_MIN`). Lien avec `--limit 50` : non vérifié.
- J11 : 14/12, refus de l'entrepôt à la reprise (`make lire-bronze` en ErreurBootstrap à 11:41, `make bootstrap-controles` « KO entrepôt » à 11:53, OK à 11:56) : cause inconnue (`learnings.md`).
- J11 : 14/12, maximum de mémoire d'airflow 2,881 Gio à 12:23:32 pendant le build dbt : nouveau maximum relevé (2,734 Gio le 01/12), sous le seuil de 3,5 Gio.
- J11 : 14/12, page 1 : fenêtre récente à 6 jours sur 7 : clos le 14/12, cause établie (aucun run de collecte_flux le 12/12, R2' ; fenêtre du 07/12 au 13/12 à 6 jours dans la note de Qlik).
- J11 : 11/12, 210 ruptures en cours sous gazole relevées dans Qlik : clos le 14/12 comme non recoupable (gold du 11/12 remplacé par les builds du 13/12 et du 14/12).
- J11 : 10/12, carte de la page 2 : un seul département dessiné sous Bretagne : clos le 11/12, cause établie (couche colorée par mesure sans les lignes à 0 ; hypothèse de la dimension réfutée), corrigée par une couche de fond (bloc 0h de l'archive, `learnings.md`).
- J11 : 10/12, F3 : départements du maximum (écart 73, ruptures 67) lus par `max_by`, ex aequo non contrôlés.
- J11 : 10/12, page 1 : fenêtre précédente (26/11 au 02/12) à 5 jours sur 7 : clos le 11/12, cause établie (28 et 29/11 absents du mart, `J11_stop0/jours_fenetres.sql`) ; la variation compare 7 jours à 5 tant que ces jours sont dans la fenêtre.
- J11 : 09/12, carte de la page 2 : seuls les départements avec au moins une rupture sont dessinés : clos le 11/12, cause établie (valeurs 0 non dessinées par la couche colorée par mesure), corrigée par une couche de fond.
- J11 : 09/12, barres de la page 2 : Indre absente sous Centre-Val de Loire : clos le 11/12, cause établie (défilement désactivé), corrigée (6 barres, Indre à 6,85 €).
- J11 : 09/12, nuage : « 5.6k dimension values » contre 5 501 communes du jour de référence avec niveau de vie ; KPI de contrôle non relevé.
- J11 : 09/12, deux lignes « lance a » dans le relevé mémoire, une seule boucle a écrit : cause inconnue.
- J11 : 08/12, mémoire d'airflow pendant le build de 12:21 à 12:23 non relevée (bloc de surveillance non lancé).
- J11 : 08/12, sous gazole, KPI ruptures 2 984 et 969 au lieu de 3 081 et 975 : cause établie et corrigée le 09/12 (bloc 0j de l'archive, `ea305fc`).
- J11 : 08/12, « Always one selected value » non trouvé dans Qlik (sélection du carburant en mode Replace) ; 11/12 : sélection du carburant non verrouillée, cause d'un écart carte et KPI (`learnings.md`) ; jetons de sélection visibles dans toute capture de relevé.
- J11 : heure de la ligne « Mise à jour du 26/11 » de la section 2 (« relu à 12:25 ») non retrouvée au bloc 0p de l'archive.
- J11 : 07/12, couche A2 de L10 (`nom & ', France'`, portée Auto) : « Loire, France » non dessinée sur le département 42, grande zone à l'ouest ; cause : hypothèse (autre entité géographique). Sans effet sur H8 (localisation par code).
- J11 : 07/12, test négatif de L9 : « Table or view not found » plutôt que « permission denied » sur `workspace.carburant_bronze.prix_flux` ; cause : hypothèse (objet invisible sans USE SCHEMA).
- J11 : 02/12 et 03/12, refus du démarrage de l'entrepôt (BadRequest, BAD_REQUEST), levé seul le 03/12 entre 12:25 et 12:56 : cause inconnue (`learnings.md`).
- J11 : 29/11, deux rejeux de `chargement_bronze` (28 et 29/11) et deux runs `transformation_dbt` en série : cause inconnue.
- J11 : `midi_utc` de `int_prix__station_jour` n'est couvert par aucun test (unit ni données).
- J11 : 01/12, rejeu de `collecte_flux` `scheduled__2026-11-30T17:00` à la reprise (06:48) en plus du run de 06:45 : cause hypothèse (pause pendant ou juste après le créneau de 17:00).
- J11 : `rupture_debut_ts` des 147 temporaires avec un prix sur J ; ruptures en cours sans département par type ; absence des DOM (hypothèse) ; tuile page 1 « Stations en rupture temporaire » avec le filtre d'âge de 9c (L7c fait le 30/11).
- J10 : 27/11, relevés toutes les 20 à 26 s sur tout le build, maximum 2,702 Gio ; pic entre deux relevés possible.
- J10 : retry à 10 minutes et délai de 30 minutes de `transformation_dbt` jamais observés (aucun échec ni dépassement).
- J10 : Asset émis pendant que `transformation_dbt` est en pause : comportement non vérifié (file d'attente ou perte).
- J10 : place disque de Docker Desktop non mesurée (image de 3,91 GB, ancienne image gardée ; build cache 6,875 GB dont 3,658 GB récupérables le 26/11 au matin).
- J10 : `dbt debug` sort en code 2 avec `--target-path` (cause probable : option refusée, non confirmée) ; les chemins passent par `DBT_TARGET_PATH` et `DBT_LOG_PATH`.
- J10 : 24/11, `.env` lu pour un contrôle de secrets (rien affiché) ; règle rappelée : contrôle par motifs seulement, entrée dans `learnings.md`.
- J9 : refus de l'entrepôt du 24/11 (`BAD_REQUEST: Cannot create the resource`, mesuré de 07:53:22 à 07:55:04, OK vers 09:18 selon les sondes de l'utilisateur) : cause inconnue.
- J9 : résolu le 26/11 par `transformation_dbt` (J10). dbt non orchestré : après chaque chargement, les tables de `carburant_gold` sont en retard sur le bronze et un enfant reconstruit seul casse son `relationships` (station 62112001, entrée le 24/11).
- J9 : bornes de prix relatives au carburant reportées : 157 lignes hors [80 %, 130 %] de la médiane de leur carburant, dont 98 en E85 (M2b).
- J9 : GPLc : 10,8 % des prix en vigueur hors rupture ont plus de 90 jours et sont exclus du mart (M7b, 21/11) ; une partie est sans doute stable et non morte.
- J9 : 367 lignes du mart sans niveau de vie ; 194 versions de `fct_prix` sans commune.
- J9 : proxy des passages : un passage sans aucun changement de prix n'apparaît pas dans `fct_prix` (`passage_flux` n'est pas au bronze).
- J9 : sous MM1 (midi en UTC), les 6 autres unit tests du mart rougissent aussi (témoins de passage autour de 11:00 UTC) : couplage documenté ; MM1b (`+01:00`) isole la règle du fuseau.
- J9 : le jour même n'est jamais exploitable (bronze arrêté vers 09:45 par le chargement de 12:20) ; la veille le devient après le chargement.

- J8 : format de `debut` : si la source corrige son étiquette `+00:00`, la conversion depuis l'heure de Paris décalera tout d'une ou deux heures en silence ; le test `rupture_debut_ts <= premiere_observation_ts` ne voit que le cas inverse.
- J8 : `to_timestamp` en échec bruyant (mode ANSI du serverless) : une valeur de `debut` illisible fait échouer toute la vue du staging (voulu, documenté).
- J8 : unit test du fuseau sur le seul gazole ; les 5 autres carburants ne sont couverts que par le filet (une mutation vue, sur le gazole).
- J8 : station 45300010, département 45 dans le flux, commune 79202 (79) dans le quotidien : warn `int_stations_ecarts_departement` (0 au 17/11) ; erreur probable du quotidien, hypothèse.
- J8 : CTE d'import `select *` sur le staging dans `int_stations__commune` : sans effet sur ses colonnes (prouvé le 23/11), à revoir si ce modèle passe sous contract.
- J8 : `make charger-bronze` n'affiche que `ERREUR ErreurBootstrap` : le diagnostic `(<classe>, <error_code>)` n'est visible que dans le log d'Airflow.
- J8 : arrêt automatique de l'entrepôt non vérifié (sollicité jusqu'à 15:58 le 23/11).
- J7 : refus de `warehouses.start` du 19/11 (08:19, 08:24, 12:25 UTC) : cause toujours inconnue ; le prochain refus donnera la classe et l'`error_code` (`29adcfd`). Aucun refus depuis.
- J7 : seuils D3b à surveiller (faux positif si le taux d'une colonne volatile chute de moitié, aucun observé).

- J6 : Parquet orphelins dans `referentiels/` du Volume (chaque chargement en ajoute un, l'ancien reste ; `ref_cog_region` en a deux) : purge à décider.
- J6 : baisse lente de la couverture attendue (une station sortie du quotidien perd son rattachement au rechargement suivant) ; à suivre au prochain rechargement, seuil 99,27 % en error.
- J6 : Île-de-Sein et Île-Molène (Finistère) sans ligne Filosofi, absence non expliquée (fiche filosofi, piège 4) ; 105 communes d'outre-mer hors champ.
- J6 : rafraîchissement manuel des référentiels, dans l'ordre : `make charger-station-commune`, puis `make charger-referentiels-bronze ARGS="--table toutes"` (ou `--table ref_station_commune`), puis `make dbt ARGS="build --select +dim_commune +int_stations__commune"`.
- J6 : le connecteur SQL de dbt démarre l'entrepôt (une observation, 08:06:57 à 08:07:45 UTC le 17/11) : à confirmer.
- J6 : mutant MI de `int_stations__commune` équivalent ; à revoir si un code porte un jour plusieurs lignes COMD ou COMA (mesuré à 0).
- J6 : warn `not_null_stg_carburants__station_etats_code_departement` : 31 lignes pour 4 stations (cause probable : versions d'état accumulées, hypothèse).

- Pente de mémoire d'Airflow : 0,103 Gio par heure aux deux mesures (06/11, 08/11) avec `parallelism=2` ; cause résiduelle non cherchée.
- Cause de la recréation de 12:20 le 06/11 : inconnue.
- Cause du SIGKILL du 30/10 14:16:28 (run de 14:15) : hypothèse (mémoire de la machine virtuelle partagée avec l'autre pile).
- Rattrapage : 274 à 1 348 versions d'état par jour d'arrêt contre environ 3 700 en continu. Interprétation (changements transitoires invisibles après une coupure) non vérifiée.
- Filosofi : 7 communes en statut `O` hors liste de la page (six de la Meuse, Leménil-Mitry), cause non vérifiée (hypothèse : sans habitants) ; Île-de-Sein et Île-Molène sans ligne, absence non expliquée ; lien entre le vide de `PR_MD60` et la correction du 06/08/2026 non établi.
- Passages à zéro insertion : rejeux de créneau lus quelques secondes après un passage ; un cas isolé le 08/11 12:45:04 sans cause vérifiée.
- Purge non branchée : `data/lots` grossit (extrapolation d'environ 550 Mo par jour, non mesurée sur 24 h) ; un lot dont l'état n'a jamais été stocké ou dont le hash suit l'ancienne règle ne sera jamais purgé (lecture du code).
- `airflow/tests` non exécuté par `make test` (non monté dans le conteneur, chemins relatifs à la racine) : option B proposée (déplacer ces tests dans `ingestion/tests`), non décidée.
- Déclencheur réel d'un retry après un chargement terminé : inconnu (hypothèse non vérifiée : arrêt de la tâche après l'ancien `unlink`). Rejeu tardif d'un vieux lot : version d'état hors ordre possible (lecture du code, non exécuté).
- 8 lots du 23/10 (08:09 à 08:45) : `maj` décalée de 2 h ; cause probable fuseau (heure de Paris lue comme UTC), hypothèse, commit du correctif non cherché.
- Traces des cycles de test de J4 : scripts et journaux dans le scratchpad (hors dépôt, non versionnés) ; seul le cycle M3b a un journal complet.
- `requirements-dev.txt` non épinglé ; `pandas==2.1.4` et `great-expectations==1.24.1` indisponibles sous Python 3.14 (d'où `requirements-databricks.txt` séparé).
- Flaky `make test` : erreurs DNS occasionnelles.
- Certification Databricks à choisir (Data Analyst ou Data Engineer Associate) avant J9.
- À reporter dans le Guide : `services` reste dans le modèle, pas d'unicité (station, hash), couverture sur l'union des `collecte_ts`, `com_arm_code` par arrondissement pour Paris, Lyon et Marseille (option D retenue en J6, voir `docs/journal/J6.md`, section « À reporter dans le Guide »), `MED_SL` principal, flux annuel en backfill (J4 ou J5), SIRENE en documentation seule (Parquet : établissements et historique), schémas d'EnergiScope intouchables, règle `--no-recreate` et son exception, `make up` recrée, `make collecte-run` écrit dans les vraies tables, `parallelism=2`, `make test-tout`, `learnings.md`, `charger` sans `unlink` et purge confirmée par le contenu, mutations d'une ligne dans une copie hors dépôt (conteneur jetable), test de transmission du jeton, règle de fenêtre (`ingestion/` hors `tests/` et `airflow/dags/` en :01 à :14 puis hors run en cours ; `ingestion/tests/` hors :00, :15, :30, :45 et hors run en cours).
