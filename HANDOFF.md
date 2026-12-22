# HANDOFF : séance du 2026-12-22, reprise après 38 h, chaîne du 22/12 surveillée
## 0. Mise à jour du 2026-12-22, reprise après 38 h, chaîne du 22/12 surveillée (à lire en premier)

Spécification : `docs/journal/J11_spec.md` (sections 9b à 9e). Debrief : `docs/journal/J11.md` (section « 22/12 : reprise après 38 h, chaîne surveillée »). Mesures : `docs/journal/J11_stop0/` (rapport `rapport_20261222.md`). Toutes les heures de ce fichier sont en UTC ; « vers » : heure donnée par l'utilisateur, convertie depuis l'heure de Paris.

Aucune séance le 21/12. Pile arrêtée du 20/12 17:01 au 22/12 07:38 (pause de 38 h 37 min 8 s, sous 48 h) ; `make reprise` lancé par l'utilisateur. Rejeu de `chargement_bronze` `scheduled__2026-12-21T12:20` au démarrage, le 22/12 de 07:38 à 07:40, en success (curseur 2026-12-20 10:00 vers 2026-12-22 05:00), suivi de `transformation_dbt` en success (`PASS=86`). Chaîne du 22/12 de 12:20 en success sans intervention (`PASS=86`, bronze égal aux attendus calculés par deux chemins, 11 comptes et 15 comptes territoriaux égaux aux attendus, mesure 9c à 0 min, jour max du gold 2026-12-19 : 20/12 et 21/12 non exploitables). Mémoire d'airflow : maximum 2,737 Gio pendant le build dbt de 12:20 (sous 3,5). make test-tout : 569, code 0. Qlik non rechargé le 22/12 (dernier rechargement le 20/12, bloc 0a). Deck mis à jour hors dépôt (relevé par l'utilisateur, non vérifié par CC). Curseurs au 2026-12-22 10:00 : règle des attendus du prochain chargement en section 1.

### Reprise du 22/12 (R1 à R6, 08:13 à 08:15)
- R1 : HEAD égal à `origin/main` (`076de60`, `git ls-remote` à 08:13:28), seul `?? docs/images/` hors suivi : push du 20/12 vérifié.
- R2 : identifiants et images égaux à la section 2 ; FinishedAt 2026-12-20 17:01:18.33 (airflow) et 17:01:18.65 (postgres) ; StartedAt 2026-12-22 07:38:26.47 (airflow) et 07:38:20.51 (postgres) ; pause de 139 028 s, soit 38 h 37 min 8 s (shell), sous 48 h.
- R3 : 0 failed depuis la reprise (seul failed de `collecte_flux` : `scheduled__2026-12-11T15:00`, clos) ; `collecte_flux` `scheduled__2026-12-20T17:15` rejoué de 07:38:34 à 07:38:52.
- R4 et R5 : curseurs au 2026-12-22 05:00 (mis à jour à 07:39:43 et 07:40:24) ; bronze lu de 08:14:31 à 08:14:59 : 650 592 et 55 643, égaux à 645 430 + 5 162 et 55 261 + 382 (COUNT Postgres sur [2026-12-20 10:00, 2026-12-22 05:00[, collecte du 20/12 de 11:56:02 à 17:00:02 seulement), doublons 0.
- R6 : 2,335 Gio, 143 PIDS à 08:15.

### Rejeu du chargement du 21/12, le 22/12 au matin
- `chargement_bronze` `scheduled__2026-12-21T12:20` de 07:38:34.04 à 07:40:29.47, success, `charger` et `controler` en attempt 1 ; entrepôt prêt en 11,1 s ; par table, appel 1 `ok` (43 fenêtres, dont 36 vides, 43 vérifiées, 7 fichiers, curseur 2026-12-20 10:00 vers 2026-12-22 05:00), appel 2 `rien_a_faire` ; `controler` : 650 592 et 55 643, doublons 0 ; 0 ligne d'hôte.
- Borne 2026-12-22 05:00 : heure pleine de (départ 07:38 moins 2 h), règle de `ingestion/fenetres.py` (bloc 0b).
- `transformation_dbt` `asset_triggered__2026-12-22T07:40:28.533617+00:00_79BtEWiz` de 07:40:29.46 à 07:42:21.49, success, `construire` attempt 1, `Done. PASS=86 WARN=0 ERROR=0 SKIP=0 NO-OP=0 REUSED=0 TOTAL=86` ; 0 ligne d'hôte.
- Mémoire de ce build non relevée ; gold de 07:42 non relu.

### Attendus du bronze (S1 à S3, 09:46)
- Plancher (08:17:06) : Postgres jusqu'au run de 08:00 inclus (665 814 et 56 371) moins bronze lu en R5 : 15 222 et 728.
- `collecte_flux` `scheduled__2026-12-22T09:45` en success (09:45:01 à 09:45:12).
- `J11_stop0/attendu_bronze_20261222.sql` : copie de `attendu_bronze_20261220.sql`, 5 lignes changées (en-tête et trois bornes de fin au 2026-12-22 10:00) ; curseurs relus à 09:46:39 au 2026-12-22 05:00.
- COUNT Postgres sur [2026-12-22 05:00, 10:00[ : 18 568 et 866 ; sur [2026-12-20 10:00, 2026-12-22 10:00[ : 23 730 et 1 248.
- Attendus (shell, `J11_stop0/attendus_bronze_20261222.txt`), deux chemins égaux : 650 592 + 18 568 = 645 430 + 23 730 = **669 160** ; 55 643 + 866 = 55 261 + 1 248 = **56 509**.

### Chaîne réelle de 12:20 (S4 à S6)
- `chargement_bronze` `scheduled__2026-12-22T12:20` de 12:20:00.28 à 12:20:45.36, success, `charger` et `controler` en attempt 1 ; par table, appel 1 `ok` (5 fenêtres, 2 vides, 5 vérifiées, 3 fichiers, curseur 2026-12-22 05:00 vers 10:00), appel 2 `rien_a_faire` ; 0 ligne d'hôte.
- `transformation_dbt` `asset_triggered__2026-12-22T12:20:44.388253+00:00_UjezBgbe` de 12:20:45.35 à 12:22:38.02, success, `construire` attempt 1, `Done. PASS=86 WARN=0 ERROR=0 SKIP=0 NO-OP=0 REUSED=0 TOTAL=86` ; 0 ligne d'hôte.
- Surveillance par `list-runs` seulement (12:20:06, 12:22:12, 12:24:17) ; aucune requête vers Databricks de 08:14:59 à 12:24:44.
- Bronze relu de 12:24:44 à 12:24:55 : **669 160** et **56 509**, égaux aux attendus, doublons 0, max `collecte_ts` 2026-12-22 09:45:01.683 ; curseurs au **2026-12-22 10:00** (mis à jour à 12:20:29 et 12:20:40).

### 11 comptes (V1, 18:09 à 18:11, attendus recalculés puis relus)

| Table | Compte | Attendu | Relu |
|---|---|---|---|
| `dim_station` | lignes | 11 692 (`m4`, `versions_dim_services_tries`) | 11 692 |
| `dim_station` | stations | 9 886 | 9 886 |
| `fct_ruptures` | événements | 53 719 | 53 719 |
| `fct_ruptures` | stations | 9 028 | 9 028 |
| `fct_prix` | lignes | 669 160 | 669 160 |
| `fct_prix` | courantes | 34 800 | 34 800 |
| `fct_prix` | stations | 9 798 | 9 798 |
| `fct_prix` | non plausibles | 0 | 0 |
| `mart_prix_commune_jour` | jours | 34 | 34 |
| `mart_prix_commune_jour` | lignes | 707 413 | 707 413 |
| `mart_prix_commune_jour` | prix de station | 1 111 313 | 1 111 313 |

Sans attendu : 22 417 ruptures en cours, 986 versions sans commune, 5 567 communes, 1 177 lignes sans niveau de vie.

### 15 comptes territoriaux (V2, 18:11 à 18:12)

| Niveau | Lignes | Somme `nb_stations` | Jours | Jour max | Non publiables |
|---|---|---|---|---|---|
| departement | 19 375 | 1 111 313 | 34 | 2026-12-19 | 496 |
| france | 204 | 1 111 313 | 34 | 2026-12-19 | 0 |
| region | 2 551 | 1 111 313 | 34 | 2026-12-19 | 1 |

Relus égaux aux attendus sur les 15 valeurs ; 0 sans région, 0 sans département. Mart et territoire inchangés depuis le 20/12.

### 20/12 et 21/12 non exploitables
- Règle (`int_prix__station_jour`, `jours_exploitables`) : passage à midi de Paris ou avant (11:00 UTC en décembre) et passage après, à 30 min au plus (`ecart_midi_max_minutes`).
- 20/12 : premier passage à 11:56:02 (R5) ; 21/12 : aucun passage (R2). Établi par R2 et R5.

### Mesure 9c (V3, gold de 12:22)
- Les quatre max à 2026-12-22 09:45:01.683141 ; écarts de 0 min.

### Valeurs pour Qlik (V4, gold du 22/12, jour max 2026-12-19, sans attendu)
- Page 1 identique au 20/12 (bloc 0a).
- Page 2 : trois valeurs changées sur 9 : ruptures gazole de moins de 7 jours 106 (93 le 20/12), `ruptures_sans_departement` 1 (null), maximum départemental 10 (12), département 68 ; [hypothèse] issues de `fct_ruptures`, alimenté jusqu'au 22/12.
- Ruptures temporaires (en cours / moins de 7 jours) : sp95 647/30, e10 367/182, sp98 471/232, e85 420/33, gazole 229/106, gplc 714/56 ; sommes (shell) 2 848 et 639.
- Territoire attendu dans Qlik (shell) : (19 375 − 496) + (204 − 0) + (2 551 − 1) = **21 633**.
- Prix et niveau de vie (V5, pour le deck) : quintiles et corrélation (0,0525 sur 5 520 communes) dans `J11.md` (section du 22/12), requêtes `J11_stop0/prix_niveau_vie.sql` et `prix_niveau_vie_corr.sql`.

### Qlik
- Non rechargé le 22/12 ; dernier rechargement le 20/12 vers 16:50 UTC sur le gold du 20/12 (bloc 0a).

### Mémoire d'airflow (S4, S7)
- Boucle `J11_stop0/memoire_20261222.txt` : 646 relevés de 09:47:13 à 12:44:48 (« lance a 09:47:11 », « fin 12:45:03 »), premier 2,386 Gio, maximum **2,737 Gio** à 12:22:33 (214 PIDS, ligne 566, build dbt), dernier 2,324 Gio ; 0 ALERTE ; aucun relevé à 4 Gio.
- Avant et après make test-tout : 2,533 Gio puis 2,551 Gio, 141 PIDS.

### Écarts du jour
- Aucun sur la chaîne.
- Attendus du 21/12 écrits le 20/12 en section 1 (borne 2026-12-21 10:00) périmés par le rejeu à la reprise : entrée de `learnings.md` du 22/12 ; section 1 réécrite sur la règle.
- Commande psql vers la base `collecte` absente du HANDOFF (deux essais ratés sans effet) : ajoutée en section 5.

### Tests et commits
- make test-tout de 18:17:11 à 18:18:09 : 485 + 79 + 5 = **569** (attendu recalculé par `--collect-only` de 18:14:30 à 18:14:39), code 0.
- Commits du 22/12 : celui de ce HANDOFF.
- État du dépôt : origin/main à 076de60 au début de la séance ; push prévu juste après ce commit, à vérifier par git ls-remote à la reprise.

## 0a. Archive du 2026-12-20, chaîne du 20/12 surveillée sans présence

Archive : le bloc 0 fait foi.

Spécification : `docs/journal/J11_spec.md` (sections 9b à 9e). Debrief : `docs/journal/J11.md` (section « 20/12 : chaîne du 20/12 surveillée sans présence »). Mesures : `docs/journal/J11_stop0/` (rapport `rapport_20261220.md`). Toutes les heures de ce fichier sont en UTC ; « vers » : heure donnée par l'utilisateur, convertie depuis l'heure de Paris.

Reprise du 20/12 sans écart (pause du 19/12 de 19 h 18 min 31 s). Pile arrêtée du 19/12 16:37 au 20/12 11:55, aucun run de 09:45 ; gold arrêté au 19/12 16:30. Chaîne du 20/12 en success sans intervention, utilisateur absent (`PASS=86`, bronze égal aux attendus de la copie datée, 11 comptes et 15 comptes territoriaux égaux aux attendus, mesure 9c à 0 min, jour max du gold 2026-12-19). Mémoire d'airflow : maximum 2,599 Gio pendant le build dbt (sous 3,5). make test-tout non relancé le 20/12 (aucun code changé, dernier 569 le 19/12). Qlik rechargé vers 16:50 UTC sur le gold du 20/12 (relevé par l'utilisateur) : Reference 1, Territoire 21 633, CommuneJour 707 413, Commune 34 920, RupturesTemporaires 2 693, 0 clé synthétique, Finished successfully ; Territoire, CommuneJour et RupturesTemporaires égaux aux valeurs de S7. Valeurs des pages 1 et 2 non relevées. Curseurs au 2026-12-20 10:00 : attendus du 21/12 en section 1.

### Reprise du 20/12 (S0 à S3)
- S1 : HEAD égal à `origin/main` (`5725c9d`, `git ls-remote` entre 11:58:33 et 11:58:58), seul `?? docs/images/` hors suivi : push du 19/12 vérifié.
- S2 : identifiants et images égaux à la section 2 ; FinishedAt 2026-12-19 16:37:18.80 (airflow) et 16:37:19.18 (postgres) ; StartedAt 2026-12-20 11:55:49.20 (airflow) et 11:55:43.38 (postgres), pile relancée par l'utilisateur ; pause de 69 511 s, soit 19 h 18 min 31 s (shell), sous 48 h.
- S3 : aucun run de `chargement_bronze` ni de `transformation_dbt` depuis la pause (derniers : `manual__2026-12-19T13:23:15..._CqkdbEF5` et `asset_triggered__2026-12-19T13:24:25..._1twqeiUZ`, success) ; curseurs au 2026-12-19 11:00.
- `collecte_flux` : rejeu `scheduled__2026-12-19T16:45` de 11:55:56 à 11:56:12, `scheduled__2026-12-20T11:45` de 11:56:14 à 11:56:27 ; aucun run entre les deux (pile arrêtée), donc aucun run de 09:45 le 20/12.

### Attendus du bronze (S4, avant 12:10)
- `J11_stop0/attendu_bronze_20261220.sql` : copie de `attendu_bronze_20261219.sql`, 5 lignes changées (en-tête et trois bornes de fin au 2026-12-20 10:00).
- Bronze lu de 11:58:58 à 11:59:23 : 644 696 et 55 143, doublons 0, max `collecte_ts` 2026-12-19 10:45:01.400.
- COUNT Postgres à 11:59:30 sur [2026-12-19 11:00, 2026-12-20 10:00[ : 734 (`prix_flux`) et 118 (`station_etat_flux`) ; la plage ne contient que la collecte du 19/12 de 11:00 à 16:30.
- Attendus (shell, 11:59:36, `J11_stop0/attendus_bronze_20261220.txt`) : 644 696 + 734 = **645 430** et 55 143 + 118 = **55 261**.

### Chaîne réelle de 12:20 (S6, utilisateur absent)
- `chargement_bronze` `scheduled__2026-12-20T12:20` de 12:20:00.04 à 12:21:15.27, success, `charger` (12:20:00.08 à 12:21:10.22) et `controler` (12:21:10.78 à 12:21:14.88) en attempt 1 ; entrepôt prêt en 11,1 s ; par table, appel 1 `ok` (23 fenêtres, 17 vides, 23 vérifiées, 6 fichiers, curseur 2026-12-19 11:00 vers 2026-12-20 10:00), appel 2 `rien_a_faire` ; `controler` : 645 430 et 55 261, doublons 0 ; 0 ligne d'hôte.
- `transformation_dbt` `asset_triggered__2026-12-20T12:21:14.939721+00:00_Jg0MZJF6` de 12:21:15.26 à 12:23:04.93, success, `construire` attempt 1, `Done. PASS=86 WARN=0 ERROR=0 SKIP=0 NO-OP=0 REUSED=0 TOTAL=86` ; 0 ligne d'hôte.
- Surveillance par `list-runs` seulement (12:20:04, 12:22:10, 12:24:15) ; aucune requête vers Databricks de 11:59:23 à 12:24:19.
- Bronze relu de 12:24:50 à 12:25:01 : **645 430** et **55 261**, égaux aux attendus, doublons 0, max `collecte_ts` 2026-12-19 16:30:01.700 ; curseurs au **2026-12-20 10:00** (mis à jour à 12:20:46 et 12:21:10).

### 11 comptes (S7, 12:25 à 12:26, attendus recalculés puis relus)

| Table | Compte | Attendu | Relu |
|---|---|---|---|
| `dim_station` | lignes | 11 681 (`m4`, `versions_dim_services_tries`) | 11 681 |
| `dim_station` | stations | 9 886 | 9 886 |
| `fct_ruptures` | événements | 52 783 | 52 783 |
| `fct_ruptures` | stations | 9 026 | 9 026 |
| `fct_prix` | lignes | 645 430 | 645 430 |
| `fct_prix` | courantes | 34 785 | 34 785 |
| `fct_prix` | stations | 9 796 | 9 796 |
| `fct_prix` | non plausibles | 0 | 0 |
| `mart_prix_commune_jour` | jours | 34 | 34 |
| `mart_prix_commune_jour` | lignes | 707 413 | 707 413 |
| `mart_prix_commune_jour` | prix de station | 1 111 313 | 1 111 313 |

Sans attendu : 22 254 ruptures en cours, 906 versions sans commune, 5 567 communes, 1 177 lignes sans niveau de vie.

### 15 comptes territoriaux (S7, 12:26 à 12:27)

| Niveau | Lignes | Somme `nb_stations` | Jours | Jour max | Non publiables |
|---|---|---|---|---|---|
| departement | 19 375 | 1 111 313 | 34 | 2026-12-19 | 496 |
| france | 204 | 1 111 313 | 34 | 2026-12-19 | 0 |
| region | 2 551 | 1 111 313 | 34 | 2026-12-19 | 1 |

Relus égaux aux attendus sur les 15 valeurs ; 0 sans région, 0 sans département.

### Mesure 9c (S7, gold de 12:23)
- Les quatre max à 2026-12-19 16:30:01.700031 ; écarts de 0 min.

### Valeurs pour le rechargement Qlik (S7, gold du 20/12, jour max 2026-12-19, sans attendu)
- Page 1 : médianes France e10 1,87, e85 0,858, gazole 1,899, gplc 1,079, sp95 1,954, sp98 1,985 ; pleins de 50 L 93,5, 42,9, 94,95, 53,95, 97,7, 99,25 ; variations -0,760 %, -0,841 %, -3,052 %, +0,150 %, -0,622 %, -0,124 % ; fenêtre récente de 7 jours, précédente de 6 jours ; départements publiables 94, 94, 96, 81, 94, 94.
- Page 2 (gazole) : 96 départements publiables, écart max 21,55 € (73), 93 ruptures de moins de 7 jours, `ruptures_sans_departement` null, maximum départemental 12 (68), 5 520 communes du nuage.
- Ruptures temporaires (en cours / moins de 7 jours) : sp95 648/35, e10 306/124, sp98 388/155, e85 407/20, gazole 212/93, gplc 732/80 ; sommes (shell) 2 693 et 507.
- `jours_fenetres.sql` : 12 jours, sortie identique à celles du 18/12 et du 19/12 (1 006 caractères, même md5 ; mutation d'une valeur détectée).
- Territoire attendu dans Qlik (shell) : (19 375 − 496) + (204 − 0) + (2 551 − 1) = **21 633**.

### Qlik
- Qlik rechargé vers 16:50 UTC sur le gold du 20/12 (relevé par l'utilisateur) : Reference 1, Territoire 21 633, CommuneJour 707 413, Commune 34 920, RupturesTemporaires 2 693, 0 clé synthétique, Finished successfully ; Territoire, CommuneJour et RupturesTemporaires égaux aux valeurs de S7. Valeurs des pages 1 et 2 non relevées.

### Mémoire d'airflow (S5, S8)
- Boucle `J11_stop0/memoire_20261220.txt` : 167 relevés de 11:59:45 à 12:44:46 (« lance a 11:59:43 », « fin 12:45:01 »), premier 2,248 Gio, maximum **2,599 Gio** à 12:22:49 (215 PIDS, ligne 87, build dbt), dernier 2,207 Gio ; 0 ALERTE ; aucun relevé à 4 Gio.
- Relevé à 16:55 : 2,287 Gio, 141 PIDS.

### Écarts du jour
- Aucun sur la chaîne. [hypothèse] COUNT faible (734 et 118) dû à la pause de 16:37 à 11:55 ; volumes horaires non mesurés.

### Tests et commits
- make test-tout non relancé le 20/12 (aucun code changé, dernier 569 le 19/12).
- Commits du 20/12 : celui de ce HANDOFF.
- État du dépôt : origin/main à 5725c9d au début de la séance ; push prévu juste après ce commit, à vérifier par git ls-remote à la reprise.

## 0b. Archive du 2026-12-19, refus de l'entrepôt, chaîne rattrapée par un run manuel, Qlik rechargé

Archive : le bloc 0 fait foi.

Spécification : `docs/journal/J11_spec.md` (sections 9b à 9e). Debrief : `docs/journal/J11.md` (section « 19/12 : refus de l'entrepôt, chaîne rattrapée par un run manuel, Qlik rechargé »). Mesures : `docs/journal/J11_stop0/` (rapports `rapport_20261219.md` et `rapport_20261219_rattrapage.md`). Toutes les heures de ce fichier sont en UTC ; « vers » : heure donnée par l'utilisateur, convertie depuis l'heure de Paris.

Reprise du 19/12 sans écart (pause du 18/12 de 15 h 45 min 51 s). Entrepôt refusé de 08:58 à 12:46 (`ErreurBootstrap`, BAD_REQUEST, cause inconnue) : `chargement_bronze` `scheduled__2026-12-19T12:20` failed sans rien écrire. Entrepôt démarré à la main dans l'interface à 13:01:59 (relevé par l'utilisateur), puis chaîne rattrapée par un run manuel : `transformation_dbt` en success (`PASS=86`), bronze égal aux attendus recalculés pour la borne de 11:00, 11 comptes et 15 comptes territoriaux égaux aux attendus, mesure 9c à 0 min, jour max du gold 2026-12-18. Qlik rechargé vers 15:15, valeurs égales aux relectures dbt ; pages Contrôles et 3 créées ; 5 captures dans `docs/images/` (non suivies). Mémoire d'airflow : maximum 2,671 Gio pendant le build dbt (sous 3,5). `make test-tout` 569. Aucun code changé. **Curseurs au 2026-12-19 11:00, et non 10:00** : attendus du 20/12 en section 1.

### Reprise du 19/12
- HEAD égal à `origin/main` (`240aaf9`, `git ls-remote` à 08:58:09), dépôt propre : push du 18/12 vérifié.
- Identifiants et images égaux à la section 2 ; FinishedAt 2026-12-18 16:48:29.40 (airflow) et 16:48:29.74 (postgres) ; StartedAt 2026-12-19 08:34:20.37 (airflow) et 08:34:17.69 (postgres) ; pause de 56 751 s, soit 15 h 45 min 51 s (shell), sous 48 h.
- `collecte_flux` : 21 runs du 18/12 après 12:00, 0 failed ; rejeu `scheduled__2026-12-18T17:00` de 08:34:28.63 à 08:34:52.57, success ; `passage_flux` 08:34:42 : 33 626 lignes lues, 8 630 prix insérés, 226 états changés ; runs de 08:30 et 08:45 du 19/12 en success. Historique visible : 1 027 runs, 1 failed (`scheduled__2026-12-11T15:00`, cause établie ci-dessous).
- Aucun run de `chargement_bronze` ni de `transformation_dbt` depuis la pause ; curseurs au 2026-12-18 10:00 ; mémoire à 09:07:44 : 2,076 Gio, 139 PIDS.
- Outils copiés du scratchpad dans `docs/journal/J11_stop0/outils/` (ignoré par git) : `show18.sh`, `boucle_memoire16.sh` (chemin de `ligne_memoire.awk` relatif au script), `ligne_memoire.awk` (seuil testé : 3.499 sans ALERTE, 3.500 avec ; mutation `>=` en `>` détectée). Le scratchpad n'est plus la seule copie.

### Refus de l'entrepôt (08:58 à 12:46)
- `make lire-bronze` en `ErreurBootstrap` à 08:58:37, 09:03:54, 09:45:31 et 11:00:10 ; `make bootstrap-controles` « KO entrepôt » (variables et authentification OK) à 09:04:07 et 12:46:11.
- `chargement_bronze` `scheduled__2026-12-19T12:20` de 12:20:00.83 à 12:25:07.67, failed : `charger` failed aux 2 tentatives (12:20:03.38 et 12:25:05.61), « démarrage de l'entrepôt impossible (BadRequest, BAD_REQUEST) » ; `controler` upstream_failed ; rien écrit (curseurs inchangés) ; `transformation_dbt` non déclenché.
- Entrepôt démarré à la main dans l'interface à 13:01:59 (relevé par l'utilisateur) ; `make bootstrap-controles` 3 OK à 13:02.
- Cause : inconnue. [hypothèse] démarrage par API refusé, démarrage par l'interface accepté. Refus déjà notés en section 7 : 19/11, 24/11, 02 et 03/12, 14/12.

### Run failed du 11/12 15:00 (clos)
- Cause établie : lot d'états de 1 906 lignes, sous `LIGNES_MIN = 5_000` de `quality/gx/station_etat_flux.py` ; GX a refusé le lot (`valider` failed, `AirflowFailException` « Lot invalide ... expect_table_row_count_to_be_between ») ; `charger` upstream_failed. Cause du flux réduit (1 906 stations) : inconnue.

### Attendus du rattrapage (13:03)
- Bronze relu à 13:03:17 : 630 854 et 54 557, doublons 0, max `collecte_ts` 2026-12-18 09:45:01.226 (égal au bloc 0c).
- Borne : heure pleine de (heure de départ − 2 h), par `ingestion/fenetres.py` (heure courante `datetime.now(timezone.utc)`, pas la logical_date) ; départ entre 13:00 et 13:59 : borne 2026-12-19 11:00.
- COUNT Postgres sur [2026-12-18 10:00, 2026-12-19 11:00[ : 13 842 et 586. Attendus (shell, 13:03:42, `J11_stop0/attendus_bronze_20261219_rattrapage.txt`) : **644 696** et **55 143**. Les attendus de 09:45 (borne 10:00 : 644 175 et 55 116) sont caducs.

### Rattrapage par un run manuel
- `airflow tasks clear` en essai (`echo n`, run `scheduled__2026-12-19T12:20`, `charger` et `controler`) : « Nothing to clear. » au lieu de 2 task instances ; cause non analysée ; rien effacé.
- `airflow dags trigger chargement_bronze` à 13:23:13 : `manual__2026-12-19T13:23:15.238356+00:00_CqkdbEF5`, success. `charger` de 13:23:16.50 à 13:24:20.44, attempt 1 (entrepôt prêt en 0,5 s) ; par table, appel 1 `ok` (25 fenêtres, 15 vides, 25 vérifiées, 10 fichiers, curseur 2026-12-18 10:00 vers 2026-12-19 11:00), appel 2 `rien_a_faire`. `controler` de 13:24:20.75 à 13:24:25.13. 0 ligne d'hôte.
- `transformation_dbt` `asset_triggered__2026-12-19T13:24:25.196889+00:00_1twqeiUZ` de 13:24:25.57 à 13:26:14.82, success, `construire` attempt 1, `Done. PASS=86 WARN=0 ERROR=0 SKIP=0 NO-OP=0 REUSED=0 TOTAL=86` ; 0 ligne d'hôte.
- Surveillance par `list-runs` et `states-for-dag-run` seulement ; aucune requête vers Databricks avant la fin de `transformation_dbt`.
- Bronze relu de 13:26:59 à 13:27:11 : **644 696** et **55 143**, égaux aux attendus, doublons 0, max `collecte_ts` 2026-12-19 10:45:01.400 ; curseurs au **2026-12-19 11:00** (mis à jour à 13:23:53 et 13:24:20).

### 11 comptes (après 13:27, attendus recalculés puis relus)

| Table | Compte | Attendu | Relu |
|---|---|---|---|
| `dim_station` | lignes | 11 681 (`m4`, `versions_dim_services_tries`) | 11 681 |
| `dim_station` | stations | 9 886 | 9 886 |
| `fct_ruptures` | événements | 52 683 | 52 683 |
| `fct_ruptures` | stations | 9 026 | 9 026 |
| `fct_prix` | lignes | 644 696 | 644 696 |
| `fct_prix` | courantes | 34 785 | 34 785 |
| `fct_prix` | stations | 9 796 | 9 796 |
| `fct_prix` | non plausibles | 0 | 0 |
| `mart_prix_commune_jour` | jours | 33 | 33 |
| `mart_prix_commune_jour` | lignes | 686 384 | 686 384 |
| `mart_prix_commune_jour` | prix de station | 1 077 907 | 1 077 907 |

Sans attendu : 22 184 ruptures en cours, 906 versions sans commune, 5 567 communes, 1 141 lignes sans niveau de vie.

### 15 comptes territoriaux

| Niveau | Lignes | Somme `nb_stations` | Jours | Jour max | Non publiables |
|---|---|---|---|---|---|
| departement | 18 805 | 1 077 907 | 33 | 2026-12-18 | 479 |
| france | 198 | 1 077 907 | 33 | 2026-12-18 | 0 |
| region | 2 476 | 1 077 907 | 33 | 2026-12-18 | 1 |

Relus égaux aux attendus sur les 15 valeurs ; 0 sans région, 0 sans département.

### Mesure 9c (gold de 13:26)
- Les quatre max à 2026-12-19 10:45:01.400076 ; écarts de 0 min.

### Valeurs pour le rechargement Qlik (gold du 19/12, jour max 2026-12-18)
- Page 1 : médianes France e10 1,876, e85 0,858, gazole 1,911, gplc 1,079, sp95 1,957, sp98 1,988 ; pleins de 50 L 93,8, 42,9, 95,55, 53,95, 97,85, 99,4 ; variations -0,632 %, -0,877 %, -2,771 %, +0,205 %, -0,593 %, -0,083 % ; fenêtres de 6 et 7 jours ; départements publiables 94, 94, 96, 81, 94, 94.
- Page 2 (gazole) : 96 départements publiables, écart max 21,55 € (73), 80 ruptures de moins de 7 jours, `ruptures_sans_departement` null, maximum départemental 12 (68), 5 516 communes du nuage.
- Ruptures temporaires (en cours / moins de 7 jours) : sp95 646/34, e10 289/108, sp98 362/130, e85 409/22, gazole 199/80, gplc 718/66 ; sommes (shell) 2 623 et 440.
- `jours_fenetres.sql` : 12 jours, sortie identique à celle du 18/12 (forme aplatie de 1 006 caractères par la même méthode, même md5 ; mutation d'une valeur détectée). Les 885 caractères des blocs 0c à 0e venaient d'une autre mise en forme.
- Territoire attendu dans Qlik (shell) : (18 805 − 479) + (198 − 0) + (2 476 − 1) = 20 999.

### Qlik (relevé par l'utilisateur)
- Rechargement vers 15:15 : Reference 1, Territoire 20 999, CommuneJour 686 384, Commune 34 920, RupturesTemporaires 2 623, 0 clé synthétique, « Finished successfully ».
- CarburantJour : 198 lignes dans le Data model viewer, égal à 33 jours × 6 carburants.
- Page 1 sous gazole : 1,911 € ; 95,55 € ; -2,8 % (du 12/12 au 18/12, 6 jours, contre du 05/12 au 11/12, 7 jours). Page 2 : 21,55 € (Savoie) ; 80 et 199 ; 5 516 communes ; 96 départements.
- Égaux aux valeurs dbt ci-dessus ; Commune 34 920 et Reference 1 sans valeur dbt relue le 19/12.
- Page Contrôles et page 3 « À propos des données » créées ; réglages de l'app non versionnés.
- 5 captures finales des pages Qlik dans `docs/images/` (gold du 19/12, relevées par l'utilisateur), non suivies, à commiter avec le README.
- Deck de présentation créé hors dépôt (artefact claude.ai).

### Mémoire d'airflow
- Boucle du matin (`J11_stop0/memoire_20261219.txt`) : 661 relevés de 09:45:54 à 12:45:04, une seule ligne « lance a », maximum 2,563 Gio à 11:00:11 (149 PIDS), 0 ALERTE.
- Boucle du rattrapage (`J11_stop0/memoire_20261219_rattrapage.txt`) : 349 relevés de 13:09:37 à 14:44:47 (« lance a 13:09:36 », « fin 14:45:02 »), premier 2,315 Gio, maximum **2,671 Gio** à 13:26:03 (211 PIDS, ligne 62, build dbt), dernier 2,271 Gio ; 0 ALERTE ; aucun relevé à 4 Gio.

### Écarts du jour (détail dans `J11.md` et `learnings.md`)
- Refus de l'entrepôt et chargement de 12:20 failed, rattrapé par un run manuel ; « Nothing to clear. » (section 7).
- Bloc S du chat reçu coupé, rapport fini par son mot de fin sans l'avoir reçu : entrée du 19/12 de `learnings.md` (ligne Symptôme corrigée le 19/12).

### Tests et commits
- `make test-tout` de 12:56:36 à 12:57:35 : 485 + 79 + 5 = **569** (attendu recalculé par `--collect-only`), code 0 ; mémoire d'airflow 2,355 Gio juste avant, 2,478 Gio juste après ; aucun code changé depuis `31c058c`.
- Commits du 19/12 : celui de ce HANDOFF.
- État du dépôt : origin/main à 240aaf9 au début de la séance ; push prévu juste après ce commit, à vérifier par git ls-remote à la reprise.

## 0c. Archive du 2026-12-18, chaîne du 18/12 surveillée sans présence

Archive : le bloc 0 fait foi.

Spécification : `docs/journal/J11_spec.md` (sections 9b à 9e). Debrief : `docs/journal/J11.md` (section « 18/12 : chaîne du 18/12 surveillée sans présence »). Mesures : `docs/journal/J11_stop0/`. Toutes les heures de ce fichier sont en UTC ; « vers » : heure donnée par l'utilisateur, convertie depuis l'heure de Paris.

Reprise du 18/12 sans écart (pause du 17/12 de 14 h 44 min 12 s). Chaîne du 18/12 en success sans intervention, utilisateur absent (`PASS=86`, bronze égal aux attendus de la copie datée, 11 comptes et 15 comptes territoriaux égaux aux attendus, mesure 9c à 0 min, jour max du gold 2026-12-17). Mémoire d'airflow : maximum 2,772 Gio pendant le build dbt (sous 3,5). `make test-tout` 569. Aucun code changé. Une preuve corrigée : la comparaison de `jours_fenetres` du 17/12 comparait deux sorties vides (entrée « 2026-12-18, comparaison de jours_fenetres : preuve vide » de `docs/journal/learnings.md`) ; refaite le 18/12, la conclusion du 17/12 tient. Prochaine séance : page 1 (carte, axe), page 3, expressions Qlik versionnées, captures, README v1, avant le 31/12 (section 1).

### Reprise du 18/12
- HEAD égal à `origin/main` (`e79dfbe`, `git ls-remote` à 07:33:05), dépôt propre : push du 17/12 vérifié.
- Identifiants et images égaux à la section 2 ; FinishedAt 2026-12-17 16:28:21.60 (airflow) et 16:28:21.97 (postgres) ; StartedAt 2026-12-18 07:12:33.89 (airflow) et 07:12:28.04 (postgres) ; pause de 53 052 s, soit 14 h 44 min 12 s (shell), sous 48 h.
- `collecte_flux` : runs planifiés de 16:00 et 16:15 le 17/12 (exécutés le 17/12), de 16:30 (rejoué le 18/12) et de 07:00 à 07:30 le 18/12, 6 en tout à 07:33, tous success ; rejeu `scheduled__2026-12-17T16:30` de 07:12:41 à 07:12:58 ; `passage_flux` 07:12:47 : 33 621 lignes lues, 8 390 prix insérés, 210 états changés ; `extraire`, `valider`, `charger` en success. Seul run failed de l'historique : `scheduled__2026-12-11T15:00`, hors plage, toujours sans mention.
- Aucun run de `chargement_bronze` ni de `transformation_dbt` depuis la pause (derniers : `scheduled__2026-12-17T12:20` et `..._yEFvcI5i`, success).
- Bronze relu de 07:33:45 à 07:34:11 : 613 584 et 53 933, doublons 0, max `collecte_ts` 2026-12-17 09:45:01.090 ; curseurs au 2026-12-17 10:00.
- Mémoire à 07:34:13 : 2,198 Gio, 140 PIDS.

### Attendus du bronze (copie datée)
- `collecte_flux` `scheduled__2026-12-18T09:45` en success (09:45:00 à 09:45:11).
- `J11_stop0/attendu_bronze_20261218.sql` : copie de `attendu_bronze_20261217.sql`, 5 lignes changées (en-tête et trois bornes de fin au 2026-12-18 10:00).
- COUNT Postgres à 09:45:19 sur [2026-12-17 10:00, 2026-12-18 10:00[ : 17 270 (`prix_flux`) et 624 (`station_etat_flux`).
- Attendus (shell, 09:45:23, `J11_stop0/attendus_bronze_20261218.txt`) : 613 584 + 17 270 = **630 854** et 53 933 + 624 = **54 557**.

### Chaîne réelle de 12:20 (utilisateur absent)
- `chargement_bronze` `scheduled__2026-12-18T12:20` de 12:20:01.00 à 12:21:26.32, success, `charger` et `controler` en attempt 1 ; par table, appel 1 `ok` (24 fenêtres, 14 vides, 24 vérifiées, 10 fichiers, curseur 2026-12-17 10:00 vers 2026-12-18 10:00), appel 2 `rien_a_faire` ; `controler` sans ligne d'erreur ; 0 ligne d'hôte.
- Curseurs au 2026-12-18 10:00 (mis à jour à 12:20:51 et 12:21:20).
- `transformation_dbt` `asset_triggered__2026-12-18T12:21:25.974861..._Sm4czZQ1` de 12:21:26.31 à 12:23:19.50, success, `construire` attempt 1, `Done. PASS=86 WARN=0 ERROR=0 SKIP=0 NO-OP=0 REUSED=0 TOTAL=86` ; 0 ligne d'hôte.
- Surveillance par `list-runs` seulement de 12:20 à 12:24 ; aucune requête vers Databricks avant la fin de `transformation_dbt`.
- Bronze relu de 12:24:41 à 12:24:52 : **630 854** et **54 557**, égaux aux attendus, doublons 0, max `collecte_ts` 2026-12-18 09:45:01.226.
- Mémoire d'airflow : 663 relevés de 09:45:28 à 12:44:57 (`J11_stop0/memoire_20261218.txt`, une seule ligne « lance a 09:45:27 », dernière ligne « fin 12:45:12 »), premier 2,454 Gio, maximum **2,772 Gio** à 12:22:10 (214 PIDS, ligne 580, build dbt), qui est aussi le maximum pendant la chaîne, dernier 2,326 Gio ; 0 ALERTE ; seuil testé hors boucle à 09:45 (3.499 sans ALERTE, 3.500 avec).

### 11 comptes (12:24 à 12:26, attendus recalculés puis relus)

| Table | Compte | Attendu | Relu |
|---|---|---|---|
| `dim_station` | lignes | 11 661 (`m4`, `versions_dim_services_tries`) | 11 661 |
| `dim_station` | stations | 9 885 | 9 885 |
| `fct_ruptures` | événements | 52 327 | 52 327 |
| `fct_ruptures` | stations | 9 022 | 9 022 |
| `fct_prix` | lignes | 630 854 | 630 854 |
| `fct_prix` | courantes | 34 778 | 34 778 |
| `fct_prix` | stations | 9 795 | 9 795 |
| `fct_prix` | non plausibles | 0 | 0 |
| `mart_prix_commune_jour` | jours | 32 | 32 |
| `mart_prix_commune_jour` | lignes | 665 346 | 665 346 |
| `mart_prix_commune_jour` | prix de station | 1 044 481 | 1 044 481 |

Sans attendu : 22 137 ruptures en cours, 870 versions sans commune, 5 567 communes, 1 105 lignes sans niveau de vie.

### 15 comptes territoriaux (12:26)

| Niveau | Lignes | Somme `nb_stations` | Jours | Jour max | Non publiables |
|---|---|---|---|---|---|
| departement | 18 235 | 1 044 481 | 32 | 2026-12-17 | 462 |
| france | 192 | 1 044 481 | 32 | 2026-12-17 | 0 |
| region | 2 401 | 1 044 481 | 32 | 2026-12-17 | 1 |

Relus égaux aux attendus sur les 15 valeurs ; 0 sans région, 0 sans département ; jour max recalculé 2026-12-17 (hypothèse du bloc confirmée).

### Mesure 9c (12:27, gold de 12:23)
- Les quatre max à 2026-12-18 09:45:01.226318 ; écarts de 0 min.

### Valeurs pour le rechargement Qlik (12:27, gold du 18/12, jour max 2026-12-17, sans attendu)
- Page 1 : médianes France e10 1,879, e85 0,859, gazole 1,929, gplc 1,079, sp95 1,959, sp98 1,989 ; pleins de 50 L 93,95, 42,95, 96,45, 53,95, 97,95, 99,45 ; variations -0,430 %, -0,985 %, -2,289 %, +0,258 %, -0,564 %, -0,066 % ; fenêtres de 6 et 7 jours ; départements publiables 94, 94, 96, 80, 94, 94.
- Page 2 (gazole) : 96 départements publiables, écart max 20,10 € (28), 80 ruptures de moins de 7 jours, `ruptures_sans_departement` null, maximum départemental 12 (68), 5 522 communes du nuage.
- Ruptures temporaires en cours par carburant (en cours / moins de 7 jours) : sp95 637/22, e10 276/90, sp98 364/133, e85 403/14, gazole 201/80, gplc 701/60 ; sommes (shell) 2 582 et 399.
- `jours_fenetres.sql` (plage fixe du 26/11 au 09/12) : 12 jours, 6 carburants chacun, absents 28/11 et 29/11 ; sorties du 16/12, du 17/12 et du 18/12 identiques (forme aplatie de 885 caractères, même empreinte md5 ; mutation d'une valeur détectée).
- Méthode : `make dbt ARGS="--quiet show --output json --limit 50 --inline ..."`, script du scratchpad déjà utilisé du 14/12 au 17/12.

### Écarts du jour
- Aucun sur la chaîne. Écart de méthode : comparaison de `jours_fenetres` du 17/12 invalide (ci-dessus, entrée de `learnings.md` du 18/12) ; la phrase « valeurs identiques au 16/12 » du bloc 0d reste juste, vérifiée le 18/12.

### Tests et commits
- `make test-tout` de 12:47:02 à 12:47:40 : 485 + 79 + 5 = **569** (attendu recalculé par `--collect-only` à 12:45:31), code 0 ; mémoire d'airflow 2,489 Gio (141 PIDS) juste avant, 2,545 Gio (141 PIDS) juste après ; aucun code changé depuis `31c058c`.
- Commits du 18/12 : celui de ce HANDOFF.
- État du dépôt : origin/main à e79dfbe au début de la séance ; push prévu juste après ce commit, à vérifier par git ls-remote à la reprise.

## 0d. Archive du 2026-12-17, chaîne du 17/12 surveillée sans présence

Archive : le bloc 0 fait foi.

Spécification : `docs/journal/J11_spec.md` (sections 9b à 9e). Debrief : `docs/journal/J11.md` (section « 17/12 : chaîne du 17/12 surveillée sans présence »). Mesures : `docs/journal/J11_stop0/`. Toutes les heures de ce fichier sont en UTC ; « vers » : heure donnée par l'utilisateur, convertie depuis l'heure de Paris.

Reprise du 17/12 sans écart (pause du 16/12 de 13 h 12 min 34 s). Chaîne du 17/12 en success sans intervention, utilisateur absent (`PASS=86`, bronze égal aux attendus de la copie datée, 11 comptes et 15 comptes territoriaux égaux aux attendus, mesure 9c à 0 min, jour max du gold 2026-12-16). Mémoire d'airflow : maximum 2,826 Gio pendant le build dbt (sous 3,5). `make test-tout` 569. Aucun code changé. Requêtes `dbt show` en `--limit 50` (règle de la section 1, entrée « 2026-12-16, consigne dbt show : --limit 5 trop bas » de `docs/journal/learnings.md`). Prochaine séance : page 1 (carte, axe), page 3, expressions Qlik versionnées, captures, README v1, avant le 31/12 (section 1).

### Reprise du 17/12
- Bloc R du 16/12 renvoyé le 17/12 avec ses attendus du 16/12 : arrêt à R0 et question ; réponse de l'utilisateur « oui reprise du 17/12 », attendus recalculés.
- HEAD égal à `origin/main` (`2fc94c6`, `git ls-remote` à 08:10:22), dépôt propre : push du 16/12 vérifié.
- Identifiants et images égaux à la section 2 ; FinishedAt 2026-12-16 18:17:43.39 (airflow) et 18:17:43.78 (postgres), `make pause` du 16/12 confirmé par l'utilisateur ; StartedAt 2026-12-17 07:30:17.74 (airflow) et 07:30:11.74 (postgres) ; pause de 47 554 s, soit 13 h 12 min 34 s (shell), sous 48 h.
- `collecte_flux` : runs planifiés de 17:00 à 18:15 le 16/12 (exécutés le 16/12), de 18:30 (rejoué le 17/12) et de 07:30 à 08:00 le 17/12, 10 en tout, tous success ; rejeu `scheduled__2026-12-16T18:30` de 07:30:25 à 07:30:41 ; `passage_flux` 07:30:30 : 33 574 lignes lues, 8 516 prix insérés, 193 états changés ; `extraire`, `valider`, `charger` en success (garde-fou des 30 % non déclenché). Seul run failed de l'historique : `scheduled__2026-12-11T15:00`, hors plage, toujours sans mention.
- Aucun run de `chargement_bronze` ni de `transformation_dbt` depuis la pause (derniers : `scheduled__2026-12-16T12:20` et `..._22dUgwP7`, success).
- Bronze relu de 08:11:11 à 08:11:37 : 596 866 et 53 158, doublons 0, max `collecte_ts` 2026-12-16 09:45:00.872 ; curseurs au 2026-12-16 10:00.
- Mémoire à 08:11:38 : 2,245 Gio, 140 PIDS.

### Attendus du bronze (copie datée)
- `collecte_flux` `scheduled__2026-12-17T09:45` en success (09:45:00 à 09:45:11).
- `J11_stop0/attendu_bronze_20261217.sql` : copie de `attendu_bronze_20261216.sql`, 5 lignes changées (en-tête et trois bornes de fin au 2026-12-17 10:00).
- COUNT Postgres à 09:46:01 sur [2026-12-16 10:00, 2026-12-17 10:00[ : 16 718 (`prix_flux`) et 775 (`station_etat_flux`).
- Attendus (shell, 09:46:04, `J11_stop0/attendus_bronze_20261217.txt`) : 596 866 + 16 718 = **613 584** et 53 158 + 775 = **53 933**.

### Chaîne réelle de 12:20 (utilisateur absent)
- `chargement_bronze` `scheduled__2026-12-17T12:20` de 12:20:01.08 à 12:21:34.82, success, `charger` et `controler` en attempt 1 ; par table, appel 1 `ok` (24 fenêtres, 12 vides, 24 vérifiées, 12 fichiers, curseur 2026-12-16 10:00 vers 2026-12-17 10:00), appel 2 `rien_a_faire` ; 0 ligne d'hôte.
- Curseurs au 2026-12-17 10:00 (mis à jour à 12:20:55 et 12:21:28).
- `transformation_dbt` `asset_triggered__2026-12-17T12:21:34.690061..._yEFvcI5i` de 12:21:34.81 à 12:23:29.35, success, `construire` attempt 1, `Done. PASS=86 WARN=0 ERROR=0 SKIP=0 NO-OP=0 REUSED=0 TOTAL=86` ; 0 ligne d'hôte.
- Surveillance par `list-runs` seulement de 12:21 à 12:24 ; aucune requête vers Databricks avant la fin de `transformation_dbt`.
- Bronze relu de 12:24:37 à 12:24:49 : **613 584** et **53 933**, égaux aux attendus, doublons 0, max `collecte_ts` 2026-12-17 09:45:01.090.
- Mémoire d'airflow : 652 relevés de 09:46:11 à 12:44:53 (`J11_stop0/memoire_20261217.txt`, une seule ligne « lance a 09:46:09 », dernière ligne « fin 12:45:08 »), premier 2,447 Gio, maximum **2,826 Gio** à 12:23:13 (215 PIDS, ligne 574, build dbt), qui est aussi le maximum pendant la chaîne, dernier 2,323 Gio ; 0 ALERTE ; seuil testé hors boucle le 17/12 (3.499 sans ALERTE, 3.500 avec). `make test-tout` (12:47) a tourné après la fin de la boucle, mémoire non relevée pendant les tests.

### 11 comptes (12:24 à 12:27, attendus recalculés puis relus)

| Table | Compte | Attendu | Relu |
|---|---|---|---|
| `dim_station` | lignes | 11 651 (`m4`, `versions_dim_services_tries`) | 11 651 |
| `dim_station` | stations | 9 882 | 9 882 |
| `fct_ruptures` | événements | 52 001 | 52 001 |
| `fct_ruptures` | stations | 9 018 | 9 018 |
| `fct_prix` | lignes | 613 584 | 613 584 |
| `fct_prix` | courantes | 34 753 | 34 753 |
| `fct_prix` | stations | 9 791 | 9 791 |
| `fct_prix` | non plausibles | 0 | 0 |
| `mart_prix_commune_jour` | jours | 31 | 31 |
| `mart_prix_commune_jour` | lignes | 644 314 | 644 314 |
| `mart_prix_commune_jour` | prix de station | 1 011 062 | 1 011 062 |

Sans attendu : 22 168 ruptures en cours, 790 versions sans commune, 5 567 communes, 1 069 lignes sans niveau de vie.

### 15 comptes territoriaux (12:27)

| Niveau | Lignes | Somme `nb_stations` | Jours | Jour max | Non publiables |
|---|---|---|---|---|---|
| departement | 17 665 | 1 011 062 | 31 | 2026-12-16 | 444 |
| france | 186 | 1 011 062 | 31 | 2026-12-16 | 0 |
| region | 2 326 | 1 011 062 | 31 | 2026-12-16 | 1 |

Relus égaux aux attendus sur les 15 valeurs ; 0 sans région, 0 sans département ; jour max recalculé 2026-12-16 (hypothèse du bloc confirmée).

### Mesure 9c (12:28, gold de 12:23)
- Les quatre max à 2026-12-17 09:45:01.090173 ; écarts de 0 min.

### Valeurs pour le rechargement Qlik (12:28 à 12:29, gold du 17/12, jour max 2026-12-16, sans attendu)
- Page 1 : médianes France e10 1,884, e85 0,859, gazole 1,940, gplc 1,082, sp95 1,959, sp98 1,990 ; pleins de 50 L 94,20, 42,95, 97,00, 54,10, 97,95, 99,50 ; variations -0,255 %, -0,935 %, -1,778 %, +0,340 %, -0,529 %, -0,057 % ; fenêtres de 6 et 7 jours ; départements publiables 94, 94, 96, 79, 94, 94.
- Page 2 (gazole) : 96 départements publiables, écart max 19,15 € (73), 83 ruptures de moins de 7 jours, `ruptures_sans_departement` null, maximum départemental 12 (68), 5 516 communes du nuage.
- Ruptures temporaires en cours par carburant (en cours / moins de 7 jours) : sp95 641/26, e10 286/99, sp98 385/155, e85 405/17, gazole 201/83, gplc 701/60 ; sommes (shell) 2 619 et 440.
- `jours_fenetres.sql` (plage fixe du 26/11 au 09/12) : 12 jours, 6 carburants chacun, absents 28/11 et 29/11 ; valeurs identiques au 16/12 (comparaison des sorties JSON).
- Méthode : `make dbt ARGS="--quiet show --output json --limit 50 --inline ..."`, script du scratchpad déjà utilisé du 14/12 au 16/12.

### Écarts du jour
- Aucun sur la chaîne. Écarts de consigne : bloc R du 16/12 renvoyé (arrêt à R0, ci-dessus) ; bloc S du 17/12 reçu en deux collages, la suite remplace la transposition du bloc S du 16/12.

### Tests et commits
- `make test-tout` de 12:47:01 à 12:47:55 : 485 + 79 + 5 = **569** (attendu recalculé par `--collect-only` à 12:45:31), code 0 ; aucun code changé depuis `31c058c`.
- Commits du 17/12 : celui de ce HANDOFF.
- État du dépôt : origin/main à 2fc94c6 au début de la séance ; push prévu juste après ce commit, à vérifier par git ls-remote à la reprise.

## 0e. Archive du 2026-12-16, chaîne du 16/12 surveillée sans présence

Archive : le bloc 0 fait foi.

Spécification : `docs/journal/J11_spec.md` (sections 9b à 9e). Debrief : `docs/journal/J11.md` (section « 16/12 : chaîne du 16/12 surveillée sans présence »). Mesures : `docs/journal/J11_stop0/`. Toutes les heures de ce fichier sont en UTC ; « vers » : heure donnée par l'utilisateur, convertie depuis l'heure de Paris.

Reprise du 16/12 sans écart (pause du 15/12 de 14 h 39 min 12 s). Chaîne du 16/12 en success sans intervention, utilisateur absent (`PASS=86`, bronze égal aux attendus de la copie datée, 11 comptes et 15 comptes territoriaux égaux aux attendus, mesure 9c à 0 min, jour max du gold 2026-12-15). Mémoire d'airflow : maximum 2,855 Gio pendant `make test-tout`, 2,84 Gio pendant le build dbt (sous 3,5). `make test-tout` 569. Aucun code changé. Prochaine séance : page 1 (carte, axe), page 3, expressions Qlik versionnées, captures, README v1, avant le 31/12 (section 1).

### Reprise du 16/12
- HEAD égal à `origin/main` (`fd3690b`, `git ls-remote` à 08:00), dépôt propre : push du 15/12 vérifié.
- Identifiants et images égaux à la section 2 ; FinishedAt 2026-12-15 16:34:00.32 (airflow) et 16:34:00.72 (postgres) ; StartedAt 2026-12-16 07:13:12.69 (airflow) et 07:13:06.79 (postgres) ; pause de 52 752 s, soit 14 h 39 min 12 s (shell), sous 48 h.
- `collecte_flux` : runs planifiés de 16:00 à 16:30 le 15/12 (exécutés le 15/12), de 16:45 (rejoué le 16/12) et de 07:00 à 08:00 le 16/12, 9 en tout, tous success ; rejeu `scheduled__2026-12-15T16:45` de 07:13:19 à 07:13:34 ; `passage_flux` 07:13:23 : 33 446 lignes lues, 7 999 prix insérés, 278 états changés ; `extraire`, `valider`, `charger` en success (garde-fou des 30 % non déclenché). Seul run failed de l'historique : `scheduled__2026-12-11T15:00`, hors plage, sans mention retrouvée par le motif `11T15` dans ce fichier ni dans `J11.md`.
- Aucun run de `chargement_bronze` ni de `transformation_dbt` depuis la pause (derniers : `scheduled__2026-12-15T12:20` et `..._upw4sinX`, success).
- Bronze relu de 08:00:57 à 08:01:25 : 580 205 et 52 270, doublons 0, max `collecte_ts` 2026-12-15 09:45:00.911 ; curseurs au 2026-12-15 10:00.
- Mémoire à 08:01:27 : 2,272 Gio, 140 PIDS.

### Attendus du bronze (copie datée)
- `collecte_flux` `scheduled__2026-12-16T09:45` en success (09:45:00 à 09:45:11).
- `J11_stop0/attendu_bronze_20261216.sql` : copie de `attendu_bronze_20261215.sql`, 5 lignes changées (en-tête et trois bornes de fin au 2026-12-16 10:00).
- COUNT Postgres à 09:45:23 sur [2026-12-15 10:00, 2026-12-16 10:00[ : 16 661 (`prix_flux`) et 888 (`station_etat_flux`).
- Attendus (shell, 09:45:27, `J11_stop0/attendus_bronze_20261216.txt`) : 580 205 + 16 661 = **596 866** et 52 270 + 888 = **53 158**.

### Chaîne réelle de 12:20 (utilisateur absent)
- `chargement_bronze` `scheduled__2026-12-16T12:20` de 12:20:00.43 à 12:21:35.65, success, `charger` et `controler` en attempt 1 ; par table, appel 1 `ok` (24 fenêtres, 14 vides, 24 vérifiées, 10 fichiers, curseur 2026-12-15 10:00 vers 2026-12-16 10:00), appel 2 `rien_a_faire` ; 0 ligne d'hôte.
- Curseurs au 2026-12-16 10:00 (mis à jour à 12:20:58 et 12:21:28).
- `transformation_dbt` `asset_triggered__2026-12-16T12:21:35.082516..._22dUgwP7` de 12:21:35.64 à 12:23:33.06, success, `construire` attempt 1, `Done. PASS=86 WARN=0 ERROR=0 SKIP=0 NO-OP=0 REUSED=0 TOTAL=86` ; 0 ligne d'hôte.
- Surveillance par `list-runs` seulement de 12:20 à 12:23 ; aucune requête vers Databricks avant la fin de `transformation_dbt`.
- Bronze relu de 12:23:48 à 12:24:00 : **596 866** et **53 158**, égaux aux attendus, doublons 0, max `collecte_ts` 2026-12-16 09:45:00.872.
- Mémoire d'airflow : 650 relevés de 09:45:35 à 12:44:46 (`J11_stop0/memoire_20261216.txt`, une seule ligne « lance a 09:45:33 », dernière ligne « fin 12:45:01 »), premier 2,454 Gio, maximum **2,855 Gio** à 12:31:16 (208 PIDS, ligne 602, pendant `make test-tout`), maximum pendant la chaîne 2,84 Gio à 12:22:30 (217 PIDS, ligne 570, build dbt), dernier 2,329 Gio ; 0 ALERTE ; seuil testé hors boucle (3.499 sans ALERTE, 3.500 avec, mutation `>=` en `>` détectée).

### 11 comptes (12:24 à 12:26, attendus recalculés puis relus)

| Table | Compte | Attendu | Relu |
|---|---|---|---|
| `dim_station` | lignes | 11 645 (`m4`, `versions_dim_services_tries`) | 11 645 |
| `dim_station` | stations | 9 880 | 9 880 |
| `fct_ruptures` | événements | 51 638 | 51 638 |
| `fct_ruptures` | stations | 9 017 | 9 017 |
| `fct_prix` | lignes | 596 866 | 596 866 |
| `fct_prix` | courantes | 34 732 | 34 732 |
| `fct_prix` | stations | 9 788 | 9 788 |
| `fct_prix` | non plausibles | 0 | 0 |
| `mart_prix_commune_jour` | jours | 30 | 30 |
| `mart_prix_commune_jour` | lignes | 623 300 | 623 300 |
| `mart_prix_commune_jour` | prix de station | 977 747 | 977 747 |

Sans attendu : 22 291 ruptures en cours, 758 versions sans commune, 5 566 communes, 1 033 lignes sans niveau de vie.

### 15 comptes territoriaux (12:26)

| Niveau | Lignes | Somme `nb_stations` | Jours | Jour max | Non publiables |
|---|---|---|---|---|---|
| departement | 17 095 | 977 747 | 30 | 2026-12-15 | 425 |
| france | 180 | 977 747 | 30 | 2026-12-15 | 0 |
| region | 2 251 | 977 747 | 30 | 2026-12-15 | 1 |

Relus égaux aux attendus sur les 15 valeurs ; 0 sans région, 0 sans département ; jour max recalculé 2026-12-15 (hypothèse du bloc confirmée).

### Mesure 9c (12:27, gold de 12:23)
- Les quatre max à 2026-12-16 09:45:00.872340 ; écarts de 0 min.

### Valeurs pour le rechargement Qlik (12:27 à 12:28, gold du 16/12, jour max 2026-12-15, sans attendu)
- Page 1 : médianes France e10 1,889, e85 0,859, gazole 1,957, gplc 1,081, sp95 1,965, sp98 1,990 ; pleins de 50 L 94,45, 42,95, 97,85, 54,05, 98,25, 99,50 ; variations -0,115 %, -0,885 %, -1,372 %, +0,334 %, -0,469 %, -0,057 % ; fenêtres de 6 et 7 jours ; départements publiables 94, 94, 96, 80, 94, 94.
- Page 2 (gazole) : 96 départements publiables, écart max 18,75 € (73), 109 ruptures de moins de 7 jours, `ruptures_sans_departement` null, maximum départemental 13 (67), 5 514 communes du nuage.
- Ruptures temporaires en cours par carburant (en cours / moins de 7 jours) : sp95 639/25, e10 328/136, sp98 423/189, e85 410/20, gazole 231/109, gplc 708/69 ; sommes (shell) 2 739 et 548.
- `jours_fenetres.sql` (plage fixe du 26/11 au 09/12) : 12 jours, 6 carburants chacun, absents 28/11 et 29/11 ; valeurs identiques au 15/12.
- Méthode : `make dbt ARGS="--quiet show --output json --limit 50 --inline ..."` (limite 50 et non 5 : page 1, ruptures par carburant et `jours_fenetres` ont 6 à 12 lignes), script du scratchpad déjà utilisé les 14/12 et 15/12.

### Écarts du jour
- Aucun sur la chaîne. Écart de méthode en S2 : `--limit 50` au lieu de `--limit 5` (ci-dessus).

### Tests et commits
- `make test-tout` de 12:31:06 à 12:32:01 : 485 + 79 + 5 = **569** (attendu recalculé par `--collect-only` à 12:28), code 0 ; aucun code changé depuis `31c058c`.
- Commits du 16/12 : celui de ce HANDOFF.
- État du dépôt : origin/main à fd3690b au début de la séance ; push prévu juste après ce commit, à vérifier par git ls-remote à la reprise.

## 0f. Archive du 2026-12-15, chaîne du 15/12 surveillée sans présence

Archive : le bloc 0 fait foi.

Spécification : `docs/journal/J11_spec.md` (sections 9b à 9e). Debrief : `docs/journal/J11.md` (section « 15/12 : chaîne du 15/12 surveillée sans présence »). Mesures : `docs/journal/J11_stop0/`. Toutes les heures de ce fichier sont en UTC ; « vers » : heure donnée par l'utilisateur, convertie depuis l'heure de Paris.

Reprise du 15/12 sans écart (pause du 14/12 de 15 h 14 min 45 s). Chaîne du 15/12 en success sans intervention, utilisateur absent (`PASS=86`, bronze égal aux attendus de la copie datée, 11 comptes et 15 comptes territoriaux égaux aux attendus, mesure 9c à 0 min, jour max du gold 2026-12-14). Mémoire d'airflow : maximum 2,855 Gio (sous 3,5). `make test-tout` 569. Aucun code changé. Prochaine séance : page 1 (carte, axe), page 3, expressions Qlik versionnées, captures, README v1, avant le 31/12 (section 1).

### Reprise du 15/12
- HEAD égal à `origin/main` (`de32fcc`, `git ls-remote` à 07:56), dépôt propre : push du 14/12 vérifié.
- Identifiants et images égaux à la section 2 ; FinishedAt 2026-12-14 15:37:43.70 (airflow) et 15:37:44.13 (postgres) ; StartedAt 2026-12-15 06:52:28 (airflow) et 06:52:22 (postgres) ; pause de 54 885 s, soit 15 h 14 min 45 s (shell), sous 48 h. Seconde `make reprise` vers 07:50 (donnée par l'utilisateur) sans trace dans StartedAt (non vérifié).
- `collecte_flux` : 3 runs le 14/12 après 15:00 et 6 le 15/12 à 07:57, tous success, aucun failed ; runs de 12:00, 12:15 et 12:30 en success (relus à 12:33) ; rejeu `scheduled__2026-12-14T15:45` de 06:52:36 à 06:52:54 ; `passage_flux` 06:52:43 : 33 147 lignes lues, 7 839 prix insérés, 448 états changés ; garde-fou des 30 % non déclenché.
- Aucun run de `chargement_bronze` ni de `transformation_dbt` entre la chaîne du 14/12 et 12:20 du 15/12.
- Bronze relu à 07:57 : 561 961 et 50 965, doublons 0, max `collecte_ts` 2026-12-14 09:45:01.106 ; curseurs au 2026-12-14 10:00.

### Attendus du bronze (copie datée)
- `collecte_flux` `scheduled__2026-12-15T09:45` en success (09:45:00 à 09:45:09).
- `J11_stop0/attendu_bronze_20261215.sql` : copie de `attendu_bronze_20261211.sql`, 5 lignes changées (en-tête et trois bornes de fin au 2026-12-15 10:00).
- COUNT Postgres à 09:45:56 sur [2026-12-14 10:00, 2026-12-15 10:00[ : 18 244 (`prix_flux`) et 1 305 (`station_etat_flux`).
- Attendus (shell, 09:46:00, `J11_stop0/attendus_bronze_20261215.txt`) : 561 961 + 18 244 = **580 205** et 50 965 + 1 305 = **52 270**.

### Chaîne réelle de 12:20 (utilisateur absent)
- `chargement_bronze` `scheduled__2026-12-15T12:20` de 12:20:00.27 à 12:21:33.70, success, `charger` et `controler` en attempt 1 ; par table, appel 1 `ok` (24 fenêtres, 14 vides, 24 vérifiées, 10 fichiers, curseur 2026-12-14 10:00 vers 2026-12-15 10:00), appel 2 `rien_a_faire` ; 0 ligne d'hôte.
- Curseurs au 2026-12-15 10:00 (mis à jour à 12:20:55 et 12:21:28).
- `transformation_dbt` `asset_triggered__2026-12-15T12:21:33.523534..._upw4sinX` de 12:21:33.69 à 12:23:28.80, success, `construire` attempt 1, `Done. PASS=86 WARN=0 ERROR=0 SKIP=0 NO-OP=0 REUSED=0 TOTAL=86` ; 0 ligne d'hôte.
- Surveillance par `list-runs` seulement de 12:20 à 12:24 ; aucune requête vers Databricks avant la fin de `transformation_dbt`.
- Bronze relu à 12:24:45 : **580 205** et **52 270**, égaux aux attendus, doublons 0, max `collecte_ts` 2026-12-15 09:45:00.911.
- Mémoire d'airflow : 653 relevés de 09:46:06 à 12:44:57 (`J11_stop0/memoire_20261215.txt`, une seule ligne « lance a », ligne « fin »), premier 2,393 Gio, maximum **2,855 Gio** à 12:23:19 (214 PIDS), dernier 2,328 Gio ; 0 ALERTE.

### 11 comptes (12:24 à 12:27, attendus recalculés puis relus)

| Table | Compte | Attendu | Relu |
|---|---|---|---|
| `dim_station` | lignes | 11 632 (`m4`, `versions_dim_services_tries`) | 11 632 |
| `dim_station` | stations | 9 879 | 9 879 |
| `fct_ruptures` | événements | 51 172 | 51 172 |
| `fct_ruptures` | stations | 9 014 | 9 014 |
| `fct_prix` | lignes | 580 205 | 580 205 |
| `fct_prix` | courantes | 34 716 | 34 716 |
| `fct_prix` | stations | 9 785 | 9 785 |
| `fct_prix` | non plausibles | 0 | 0 |
| `mart_prix_commune_jour` | jours | 29 | 29 |
| `mart_prix_commune_jour` | lignes | 602 324 | 602 324 |
| `mart_prix_commune_jour` | prix de station | 944 588 | 944 588 |

Sans attendu : 22 457 ruptures en cours, 723 versions sans commune, 5 565 communes, 998 lignes sans niveau de vie.

### 15 comptes territoriaux (12:27)

| Niveau | Lignes | Somme `nb_stations` | Jours | Jour max | Non publiables |
|---|---|---|---|---|---|
| departement | 16 525 | 944 588 | 29 | 2026-12-14 | 407 |
| france | 174 | 944 588 | 29 | 2026-12-14 | 0 |
| region | 2 176 | 944 588 | 29 | 2026-12-14 | 1 |

Relus égaux aux attendus sur les 15 valeurs ; 0 sans région, 0 sans département.

### Mesure 9c (12:27, gold de 12:23)
- Les quatre max à 2026-12-15 09:45:00.911796 ; écarts de 0 min.

### Valeurs pour le rechargement Qlik (12:28, gold du 15/12, jour max 2026-12-14, sans attendu)
- Page 1 : médianes France e10 1,896, e85 0,859, gazole 1,969, gplc 1,081, sp95 1,969, sp98 1,990 ; pleins de 50 L 94,80, 42,95, 98,45, 54,05, 98,45, 99,50 ; variations -0,028 %, -0,729 %, -1,164 %, +0,343 %, -0,421 %, -0,057 % ; fenêtres de 6 et 7 jours ; départements publiables 94, 94, 96, 80, 94, 94.
- Page 2 (gazole) : 96 départements publiables, écart max 19,85 € (28), 123 ruptures de moins de 7 jours, `ruptures_sans_departement` null, maximum départemental 24 (67), 5 502 communes du nuage.
- Ruptures temporaires en cours par carburant (en cours / moins de 7 jours) : sp95 652/41, e10 386/192, sp98 488/251, e85 423/32, gazole 246/123, gplc 709/75 ; sommes (shell) 2 904 et 714.
- `jours_fenetres.sql` (plage fixe du 26/11 au 09/12) : 12 jours, 6 carburants chacun ; absents 28/11 et 29/11.

### Écarts du jour
- Aucun.

### Tests et commits
- `make test-tout` de 12:31:03 à 12:31:57 : 485 + 79 + 5 = **569** (attendu recalculé par `--collect-only` à 12:29), tous verts ; aucun code changé depuis `31c058c`.
- Commits du 15/12 : celui de ce HANDOFF.
- État du dépôt : origin/main à de32fcc au début de la séance ; push prévu juste après ce commit, à vérifier par git ls-remote à la reprise.

## 0g. Archive du 2026-12-14, reprise du 13/12, entrepôt refusé, chaîne du 14/12, KPI de la page 1

Archive : le bloc 0 fait foi.

Spécification : `docs/journal/J11_spec.md` (sections 9b à 9e). Debrief : `docs/journal/J11.md` (section « 13/12 et 14/12 : reprise du 13/12, entrepôt refusé, chaîne du 14/12, KPI de la page 1 »). Mesures : `docs/journal/J11_stop0/`. Toutes les heures de ce fichier sont en UTC ; « vers » : heure donnée par l'utilisateur, convertie depuis l'heure de Paris.

Reprise sans séance du 13/12 par l'utilisateur (08:56 à 14:17), non transmise au bloc de reprise : deux chargements et deux builds en success. Reprise du 14/12 : entrepôt refusé de 11:41 à 11:53, levé seul avant 11:56 (cause inconnue). Chaîne du 14/12 en success sans intervention (`PASS=86`, bronze, 11 comptes et 15 comptes territoriaux égaux aux attendus, mesure 9c à 0 min, jour max du gold 2026-12-13). Mémoire d'airflow : nouveau maximum 2,881 Gio (sous 3,5). KPI de la page 1 réglés dans Qlik. 210 du 11/12 non recoupable. Aucun code changé. Prochaine séance : page 1 (carte, axe), page 3, expressions Qlik versionnées, captures, README v1, avant le 31/12 (section 1).

### Reprise du 13/12 (par l'utilisateur, relevée le 14/12)
- Identifiants et images égaux à la section 2 ; FinishedAt 2026-12-13 14:17:19.907 (airflow) et 14:17:20.240 (postgres), au lieu du 2026-12-11 16:47:28 attendu : redémarrage intermédiaire, StartedAt de cette période écrasé.
- `collecte_flux` : `scheduled__2026-12-11T16:45` fini à 16:45:09 (avant 16:47:28) ; aucun run le 12/12 ; 24 runs le 13/12, tous success, du rejeu `scheduled__2026-12-11T17:00` (08:56:12 ; 33 331 lues, 10 864 prix, 429 états) à `scheduled__2026-12-13T14:15` (14:15:09).
- `chargement_bronze` : rejeu `scheduled__2026-12-12T12:20` (08:56:12 à 08:58:16 ; 44 fenêtres dont 37 vides, 7 fichiers, curseur 11/12 10:00 vers 13/12 06:00) et `scheduled__2026-12-13T12:20` (12:20:00 à 12:20:45 ; 4 fenêtres, 2 fichiers, curseur vers 13/12 10:00), success, attempt 1, appel 2 `rien_a_faire`.
- `transformation_dbt` : `..._3oZYxO6Y` (08:58:16 à 09:00:12) et `..._h41W8WS2` (12:20:45 à 12:22:44), success, `PASS=86` ; 0 ligne d'hôte dans les six logs.
- Durées (shell) : 11/12 16:47:28 au premier run du 13/12, 40 h 08 min 44 s ; marche du 13/12, 5 h 21 min 07 s ; pause du 13/12 14:17:19 au 14/12 06:57:32, 16 h 40 min 13 s.

### Reprise du 14/12
- HEAD égal à `origin/main` (`4be6cc5`, `git ls-remote` à 11:26), dépôt propre : push du 11/12 vérifié.
- StartedAt 2026-12-14 06:57:32 (airflow), 06:57:26 (postgres) ; identifiants inchangés.
- `collecte_flux` : rejeu `scheduled__2026-12-13T14:30` (06:57:40 à 06:57:57 ; 32 976 lues, 6 163 prix, 340 états) ; garde-fou des 30 % non déclenché ; `09:45` en success.

### Entrepôt refusé (11:41 à 11:56)
- `make lire-bronze` à 11:41 : `ERREUR ErreurBootstrap`, code 1 ; `make bootstrap-controles` à 11:53 : `OK variables`, `OK authentification`, `KO entrepôt (erreur)`, code 2 ; vu Running dans l'interface vers 11:55 ; `make lire-bronze` OK à 11:56. Cause inconnue (`learnings.md`).
- Bronze à 11:56 : 550 781 et 50 099, doublons 0, égaux au contrôle après coup (535 758 + 15 023 et 49 290 + 809, COUNT Postgres sur [2026-12-11 10:00, 2026-12-13 10:00[) ; copie datée `attendu_bronze_20261214.sql` non faite.

### Chaîne réelle de 12:20
- Attendus (shell, 11:54) : 550 781 + 11 180 = **561 961** (`prix_flux`) et 50 099 + 866 = **50 965** (`station_etat_flux`), COUNT Postgres sur [2026-12-13 10:00, 2026-12-14 10:00[.
- `chargement_bronze` `scheduled__2026-12-14T12:20` de 12:20:00.08 à 12:21:36.49, success, attempt 1 ; 24 fenêtres dont 15 vides, 9 fichiers par table ; curseurs au 2026-12-14 10:00.
- `transformation_dbt` `asset_triggered__2026-12-14T12:21:36.231083..._C6WsLzcn` de 12:21:36.48 à 12:23:35.78, success, `construire` attempt 1, `Done. PASS=86 WARN=0 ERROR=0 SKIP=0 NO-OP=0 REUSED=0 TOTAL=86` ; 0 ligne d'hôte.
- Bronze relu à 12:49:23 : 561 961 et 50 965, doublons 0, max `collecte_ts` 2026-12-14 09:45:01.106.
- Mémoire d'airflow : 188 relevés de 11:53:56 à 12:44:50 (`J11_stop0/memoire_20261214.txt`, une seule ligne « lance a », ligne « fin »), premier 2,324 Gio, maximum **2,881 Gio** à 12:23:32 (212 PIDS), dernier 2,327 Gio ; 0 ALERTE ; seuil testé hors boucle et par mutation.

### 11 comptes (12:50 à 12:52, attendus recalculés puis relus)

| Table | Compte | Attendu | Relu |
|---|---|---|---|
| `dim_station` | lignes | 11 624 (`m4`, `versions_dim_services_tries`) | 11 624 |
| `dim_station` | stations | 9 876 | 9 876 |
| `fct_ruptures` | événements | 50 533 | 50 533 |
| `fct_ruptures` | stations | 9 011 | 9 011 |
| `fct_prix` | lignes | 561 961 | 561 961 |
| `fct_prix` | courantes | 34 701 | 34 701 |
| `fct_prix` | stations | 9 781 | 9 781 |
| `fct_prix` | non plausibles | 0 | 0 |
| `mart_prix_commune_jour` | jours | 28 | 28 |
| `mart_prix_commune_jour` | lignes | 581 446 | 581 446 |
| `mart_prix_commune_jour` | prix de station | 911 792 | 911 792 |

Sans attendu : 22 788 ruptures en cours, 678 versions sans commune, 5 564 communes, 963 lignes sans niveau de vie.

### 15 comptes territoriaux (12:52 à 12:53)

| Niveau | Lignes | Somme `nb_stations` | Jours | Jour max | Non publiables |
|---|---|---|---|---|---|
| departement | 15 956 | 911 792 | 28 | 2026-12-13 | 390 |
| france | 168 | 911 792 | 28 | 2026-12-13 | 0 |
| region | 2 101 | 911 792 | 28 | 2026-12-13 | 1 |

Relus égaux aux attendus sur les 15 valeurs ; 0 sans région, 0 sans département.

### Mesure 9c (12:53, gold de 12:23)
- Les quatre max à 2026-12-14 09:45:01.106697 ; écarts de 0 min.

### Recoupes par dbt (12:53 à 12:54, gold du 14/12, jour max 2026-12-13)
- Ruptures temporaires en cours 3 241, dont 1 077 de moins de 7 jours ; par carburant (en cours / moins de 7 jours) : sp95 665/55, e10 540/346, sp98 593/360, e85 436/46, gazole 299/173, gplc 708/97 (sommes égales au total).
- Page 1 : médianes France e10 1,898, e85 0,859, gazole 1,979, gplc 1,081, sp95 1,969, sp98 1,990 ; pleins de 50 L 94,90, 42,95, 98,95, 54,05, 98,45, 99,50 ; variations -0,001 %, -0,537 %, -0,958 %, +0,352 %, -0,409 %, -0,037 % ; fenêtres de 6 et 7 jours (jour absent : 12/12, aucun run de collecte_flux ce jour, R2') ; départements publiables 94, 94, 96, 80, 94, 94.
- Page 2 (gazole) : 96 départements publiables, écart max 19,20 € (28), 173 ruptures de moins de 7 jours, `ruptures_sans_departement` null, maximum départemental 16 (67), 5 513 communes du nuage.
- 210 ruptures en cours sous gazole du 11/12 : non recoupable (gold du 11/12 remplacé).

### Qlik
- KPI de la page 1 réglés (relevé par l'utilisateur) : titres courts, notes de bas d'objet avec dates `DD/MM`.
- Relevés Qlik du gold du 14/12 (relevé par l'utilisateur) : Load Data Territoire 17 834 (15 956 + 168 + 2 101 moins 391 non publiables), CommuneJour 581 446, RupturesTemporaires 3 241, 0 clé synthétique ; sous gazole : page 1 1,979 €, 98,95 €, -1,0 %, « Du 07/12 au 13/12 (6 j) contre 30/11 au 06/12 (7 j) » ; page 2 écart 19,20 € Eure-et-Loir, ruptures 173 et 299, carte 67 : 16, communes 5 513 ; tous égaux à D5 et D7. Réglages de l'app non versionnés.

### Écarts du jour (détail dans `J11.md` et `learnings.md`)
- Reprise sans séance du 13/12 par l'utilisateur (08:56 à 14:17), non transmise au bloc de reprise, constatée par FinishedAt.
- Entrepôt refusé de 11:41 à 11:53, cause inconnue.
- Consigne horaire ambiguë du chat (limite de 12:10 sans fin) : D3 à D7 différés jusqu'à l'accord de 12:49 (`learnings.md`).
- C3' non fait (pas de copie datée des attendus du bronze) ; boucle mémoire reconstruite une nouvelle fois (script dans le scratchpad de CC).

### Tests et commits
- `make test-tout` de 15:08:20 à 15:09:18 : 485 + 79 + 5 = **569** (attendu recalculé par `--collect-only`), code retour 0 ; aucun code changé depuis `31c058c`.
- Commits du 14/12 : celui de ce HANDOFF.
- État du dépôt : origin/main à 4be6cc5 au début de la séance ; push prévu juste après ce commit, à vérifier par git ls-remote à la reprise.

## 0h. Archive du 2026-12-11, chaîne du 11/12, page 2 terminée

Archive : le bloc 0 fait foi.

Spécification : `docs/journal/J11_spec.md` (sections 9b à 9e). Debrief : `docs/journal/J11.md` (section « 11/12 : chaîne du 11/12, page 2 terminée »). Mesures : `docs/journal/J11_stop0/`. Toutes les heures de ce fichier sont en UTC ; « vers » : heure donnée par l'utilisateur, convertie depuis l'heure de Paris.

Chaîne du 11/12 en success sans intervention (`PASS=86`, 11 comptes et 15 comptes territoriaux égaux aux attendus, mesure 9c à 0 min, mémoire relevée de 09:49 à 12:45, maximum 2,727 Gio). Chargement Qlik égal au gold ; page 2 terminée dans Qlik. Fenêtre précédente de la page 1 à 5 jours : 28 et 29/11 absents du mart (cause établie). Veille du poste coupée en permanence (`1832cd0`). Aucun code changé. Prochaine séance : recoupes restantes, design de la page 1, page 3, fichier versionné des expressions Qlik, captures et README, avant le 31/12 (section 1).

### Reprise du 11/12
- `make pause` du 10/12 : FinishedAt 2026-12-10 16:18:00.700 (airflow) et 16:18:01.343 (postgres), Status exited ; identifiants et images égaux à la section 2.
- HEAD égal à `origin/main` (`31c058c`, `git ls-remote` à 06:41), dépôt propre : push du 10/12 vérifié.
- `make reprise` à 06:41:30 (`Started`, aucun `Recreate`, verdict EN ATTENTE), relancé à 06:47:06 (`Running`, verdict OK). StartedAt 2026-12-11 06:41:36 (airflow), 06:41:30 (postgres) ; identifiants inchangés.
- `collecte_flux` : rejeu `scheduled__2026-12-10T16:30` (06:41:46 à 06:42:04, 7 701 prix et 225 états insérés), puis `scheduled__2026-12-11T06:30` (06:42:05 à 06:42:15) et `06:45`, success. `chargement_bronze` et `transformation_dbt` : aucun rejeu.
- Mémoire d'airflow : 2,267 Gio, 139 PIDS (06:47:31).

### Page 1 : jours des deux fenêtres (07:12, gold du 10/12)
- `J11_stop0/jours_fenetres.sql` : fenêtre [26/11, 02/12] à 5 jours, 28 et 29/11 absents du mart ; fenêtre [03/12, 09/12] à 7 jours. Égal à Qlik (5 et 7).
- `J11_stop0/ruptures_temporaires_par_carburant.sql` : sommes 2 735 et 669 (égales au 10/12) ; gazole 227 et 97, égal à Qlik.

### Chaîne réelle de 12:20
- Attendus fixés à 09:48:42 : 518 020 + 17 738 = 535 758 (`prix_flux`) et 48 542 + 748 = 49 290 (`station_etat_flux`), COUNT Postgres sur [2026-12-10 10:00, 2026-12-11 10:00[ (`J11_stop0/attendu_bronze_20261211.sql`, copie datée ; copie du 10/12 inchangée) ; curseurs lus au 2026-12-10 10:00.
- `chargement_bronze` de 12:20:00.71 à 12:21:38.86, success ; `charger` et `controler` en attempt 1 (noms des logs).
- `transformation_dbt` `asset_triggered__2026-12-11T12:21:38.435105..._XdWTpEQR` de 12:21:38.85 à 12:23:39.02, `construire` attempt 1 ; `Done. PASS=86 WARN=0 ERROR=0 SKIP=0 NO-OP=0 REUSED=0 TOTAL=86` (1 min 53,01 s) ; 0 ligne d'hôte dans les trois logs.
- Bronze relu à 12:24:54 : 535 758 et 49 290, doublons 0, max `collecte_ts` 2026-12-11 09:45:01.565 ; curseurs au 2026-12-11 10:00 (mis à jour à 12:20:59 et 12:21:32).
- Mémoire d'airflow : 645 relevés de 09:49:08 à 12:44:56 (`J11_stop0/memoire_20261211.txt`, une seule boucle, une seule ligne « lance a », ligne « fin »), premier 2,354 Gio, maximum 2,727 Gio à 12:23:23 (214 PIDS), dernier 2,327 Gio ; 0 ALERTE. Seuil testé hors boucle (3.499GiB sans ALERTE, 3.500GiB avec) et par mutation (`>=` en `>` : plus d'ALERTE à 3.500GiB).

### 11 comptes (12:25 à 12:26, attendus recalculés puis relus)

| Table | Compte | Attendu | Relu |
|---|---|---|---|
| `dim_station` | lignes | 11 614 (`m4`, `versions_dim_services_tries`) | 11 614 |
| `dim_station` | stations | 9 876 | 9 876 |
| `fct_ruptures` | événements | 49 206 | 49 206 |
| `fct_ruptures` | stations | 9 006 | 9 006 |
| `fct_prix` | lignes | 535 758 | 535 758 |
| `fct_prix` | courantes | 34 675 | 34 675 |
| `fct_prix` | stations | 9 776 | 9 776 |
| `fct_prix` | non plausibles | 0 | 0 |
| `mart_prix_commune_jour` | jours | 26 | 26 |
| `mart_prix_commune_jour` | lignes | 539 516 | 539 516 |
| `mart_prix_commune_jour` | prix de station | 845 398 | 845 398 |

Sans attendu : 22 245 ruptures en cours, 615 versions sans commune, 5 562 communes, 892 lignes sans niveau de vie.

### 15 comptes territoriaux (12:27)

| Niveau | Lignes | Somme `nb_stations` | Jours | Jour max | Non publiables |
|---|---|---|---|---|---|
| departement | 14 817 | 845 398 | 26 | 2026-12-10 | 356 |
| france | 156 | 845 398 | 26 | 2026-12-10 | 0 |
| region | 1 951 | 845 398 | 26 | 2026-12-10 | 1 |

Relus égaux aux attendus sur les 15 valeurs ; 0 sans région, 0 sans département.

### Mesure 9c (12:27, gold de 12:23)
- Les quatre max à 2026-12-11 09:45:01.565279 ; écarts de 0 min (`J11_stop0/mesure_9c.sql`).

### Recoupes par dbt (12:28, gold du 11/12, jour max 2026-12-10)
- Ruptures temporaires en cours 2 703, dont 638 de moins de 7 jours (tous carburants).
- Page 1 (`J11_stop0/page1_controles.sql`) : médianes France e10 1,899, e85 0,865, gazole 1,999, gplc 1,080, sp95 1,970, sp98 1,990 ; pleins de 50 L 94,95, 43,25, 99,95, 54,00, 98,50, 99,50 ; variations -0,084 %, -0,148 %, -0,839 %, +0,178 %, -0,356 %, -0,113 % ; fenêtres de 7 et 5 jours ; départements publiables 94, 94, 96, 80, 94, 94.
- Page 2 (`J11_stop0/page2_controles.sql`, gazole) : 96 départements publiables, écart max 18,30 € (73), 82 ruptures de moins de 7 jours, `ruptures_sans_departement` null, maximum départemental 17 (67), 5 514 communes du nuage.
- Ruptures gazole en Bretagne (`J11_stop0/ruptures_temporaires_bretagne.sql`, gold du 10/12) : 35 : 1, 29 : 1 ; 22 et 56 sans ligne.

### Qlik, gold du 11/12 (relevé par l'utilisateur)
- Load Data : Territoire 16 567 = 16 924 - 357 non publiables (recalculé par CC) ; CommuneJour 539 516 (égal au mart) ; RupturesTemporaires 2 703 (égal à dbt) ; 0 clé synthétique.
- Page 2 terminée : couche de fond `=If(Len(departement_code) = 2, departement_code)` en gris `#EEEEEE` sous la couche des ruptures (orange au rouge par mesure) ; KPI à titre court, note de bas d'objet, Layout behavior Fixed ; barres « Où changer de station fait économiser le plus (plein de 50 L) » avec note P90 et P10, défilement activé ; axe du nuage en « Min/Max » ; sous-titre du nuage selon la région ; filtres laissés repliés (décision de l'utilisateur).
- Recoupes : table de recoupe du chat, 7 valeurs égales (détail non transmis à CC) ; carte, info-bulle du Bas-Rhin (67) : 17, égal à `page2_controles.sql` (17, 67) ; KPI « Nombre de communes à jour » de `test_controles` (`Count({<jour={"$(=Date(Max(jour)))"}, commune_niveau_vie_median_eur={"*"}>} DISTINCT commune_code)`) : 5 514, égal à `page2_controles.sql` (5 514) ; relevés par l'utilisateur sous gazole, sans région ; 210 ruptures en cours sous gazole : non mesuré par dbt.
- Réglages de l'app non versionnés.

### Écarts du jour (détail dans `J11.md` et `learnings.md`)
- Quatre leçons Qlik (`learnings.md`, 11/12) : départements à 0 non dessinés par une couche colorée par mesure ; écart carte et KPI dû à deux carburants sélectionnés ; barres masquées sans défilement ; axe du nuage en « Max » seul.
- Boucle mémoire reconstruite (texte du 10/12 non conservé) ; lignes d'hôte comptées par un motif choisi par CC (motif habituel non retrouvé).

### Tests et commits
- `make test-tout` de 12:46:15 à 12:47:13 : 485 + 79 + 5 = **569**, code retour 0 ; aucun code changé depuis `31c058c`.
- Commits du 11/12 : `1832cd0` (veille du poste) et celui de ce HANDOFF.
- État du dépôt : origin/main à 31c058c au début de la séance ; push prévu juste après ce commit, à vérifier par git ls-remote à la reprise.

## 0i. Archive du 2026-12-10, chaîne surveillée sans présence, recoupes Qlik du gold du 10/12

Archive : le bloc 0 fait foi.

Spécification : `docs/journal/J11_spec.md` (sections 9b à 9e). Debrief : `docs/journal/J11.md` (section « 10/12 : chaîne surveillée sans présence, recoupes Qlik du gold du 10/12 »). Mesures : `docs/journal/J11_stop0/`. Toutes les heures de ce fichier sont en UTC ; « vers » : heure donnée par l'utilisateur, convertie depuis l'heure de Paris.

Chaîne du 10/12 en success sans intervention (`PASS=86`, 11 comptes et 15 comptes territoriaux égaux aux attendus, mesure 9c à 0 min, mémoire relevée de 10:10 à 12:45, maximum 2,654 Gio). Chargement Qlik égal au gold ; recoupes des pages 1 et 2 par dbt. Aucun code changé. Prochaine séance : réglages de la page 2 (carte d'abord), relevés Qlik, jours du mart du 26/11 au 02/12, design de la page 1, page 3, captures et README, avant le 31/12 (section 1).

### Reprise du 10/12
- `make pause` du 09/12 à 17:17:22 (FinishedAt 17:17:22.835 et 17:17:23.433) ; push du 09/12 à 17:17:08 (relevé par l'utilisateur, non vérifié) ; mémoire avant la pause 2,411 Gio et 141 PIDS (relevé par l'utilisateur, non vérifié).
- StartedAt 2026-12-10 07:21:13 (airflow), 07:21:07 (postgres) ; identifiants et images égaux à la section 2. HEAD égal à `origin/main` (`013cbd8`, `git ls-remote` à 08:48:02), dépôt propre.
- `collecte_flux` : rejeu `scheduled__2026-12-09T17:30` (07:21:21 à 07:21:47) puis `scheduled__2026-12-10T07:15` (07:21:48 à 07:22:00), success ; tous success jusqu'à 09:45. `chargement_bronze` : aucun rejeu.
- Mémoire d'airflow : 2,191 Gio, 139 PIDS (08:48:16).

### Chaîne réelle de 12:20
- Attendus fixés à 09:46:22 : 501 567 + 16 453 = 518 020 (`prix_flux`) et 47 710 + 832 = 48 542 (`station_etat_flux`), COUNT Postgres sur [2026-12-09 10:00, 2026-12-10 10:00[ (`J11_stop0/attendu_bronze_20261210.sql`, copie datée ; original inchangé) ; recomptés à 10:12:07, égaux ; curseurs lus au 2026-12-09 10:00.
- `chargement_bronze` de 12:20:00.28 à 12:21:32.79, success, attempt 1 (noms des logs).
- `transformation_dbt` `asset_triggered__2026-12-10T12:21:32.670516..._DgTSkBjB` de 12:21:32.78 à 12:23:26.77, `construire` attempt 1 ; `Done. PASS=86 WARN=0 ERROR=0 SKIP=0 NO-OP=0 REUSED=0 TOTAL=86` (1 min 47,61 s) ; 0 ligne d'hôte dans les trois logs.
- Bronze relu à 13:40 : 518 020 et 48 542, doublons 0, max `collecte_ts` 2026-12-10 09:45:00.663 ; curseurs au 2026-12-10 10:00 (mis à jour à 12:20:56 et 12:21:27).
- Mémoire d'airflow : 567 relevés de 10:10:54 à 12:44:55 (`J11_stop0/memoire_20261210.txt`, une seule boucle, une seule ligne « lance a »), premier 2,196 Gio, maximum 2,654 Gio à 12:22:24 (211 PIDS), dernier 2,327 Gio ; 0 ALERTE. Seuil testé hors boucle : 3.499GiB sans ALERTE, 3.500GiB et 3.600GiB avec.

### 11 comptes (13:40 à 13:42, attendus recalculés puis relus)

| Table | Compte | Attendu | Relu |
|---|---|---|---|
| `dim_station` | lignes | 11 602 (`m4`, `versions_dim_services_tries`) | 11 602 |
| `dim_station` | stations | 9 872 | 9 872 |
| `fct_ruptures` | événements | 48 811 | 48 811 |
| `fct_ruptures` | stations | 9 004 | 9 004 |
| `fct_prix` | lignes | 518 020 | 518 020 |
| `fct_prix` | courantes | 34 646 | 34 646 |
| `fct_prix` | stations | 9 771 | 9 771 |
| `fct_prix` | non plausibles | 0 | 0 |
| `mart_prix_commune_jour` | jours | 25 | 25 |
| `mart_prix_commune_jour` | lignes | 518 531 | 518 531 |
| `mart_prix_commune_jour` | prix de station | 812 115 | 812 115 |

Sans attendu : 22 276 ruptures en cours, 573 versions sans commune, 5 562 communes, 857 lignes sans niveau de vie.

### 15 comptes territoriaux (13:43)

| Niveau | Lignes | Somme `nb_stations` | Jours | Jour max | Non publiables |
|---|---|---|---|---|---|
| departement | 14 247 | 812 115 | 25 | 2026-12-09 | 338 |
| france | 150 | 812 115 | 25 | 2026-12-09 | 0 |
| region | 1 876 | 812 115 | 25 | 2026-12-09 | 1 |

Relus égaux aux attendus sur les 15 valeurs ; 0 sans région, 0 sans département.

### Mesure 9c (13:43, gold de 12:23)
- Les quatre max à 2026-12-10 09:45:00.663023 ; écarts de 0 min (`J11_stop0/mesure_9c.sql`).

### Qlik, gold du 10/12 (relevé par l'utilisateur, chargement vers 13:5x)
- Territoire 15 934 = 16 273 - 339 non publiables (recalculé par CC) ; CommuneJour 518 531 (égal au mart) ; RupturesTemporaires 2 735.
- Aucune modification dans Qlik l'après-midi du 10/12 (information de l'utilisateur) : aucun réglage de la page 2 fait, tous reportés à la prochaine séance (section 1).

### Recoupes par dbt (15:40, gold du 10/12, jour max 2026-12-09)
- Ruptures temporaires en cours 2 735 (égal à Qlik), dont 669 de moins de 7 jours.
- Page 1 (`J11_stop0/page1_controles.sql`) : médianes France e10 1,899, e85 0,865, gazole 1,999, gplc 1,079, sp95 1,972, sp98 1,990 ; pleins de 50 L 94,95, 43,25, 99,95, 53,95, 98,60, 99,50 ; variations -0,399 %, -0,082 %, -1,353 %, +0,037 %, -0,419 %, -0,293 % ; fenêtres de 7 et 5 jours ; départements publiables 94, 94, 96, 81, 94, 94.
- Page 2 (`J11_stop0/page2_controles.sql`, gazole) : 96 départements publiables, écart max 17,64 € (73), 97 ruptures de moins de 7 jours dont 1 sans département, maximum départemental 15 (67), 5 510 communes du nuage.
- Valeurs de Qlik des pages 1 et 2 : non relevées.

### Écarts du jour (détail dans `J11.md` et `learnings.md`)
- Premier résumé du relevé mémoire faux (2,348 Gio à 12:00:10) : awk lisait `$1` (l'heure) au lieu de `$2` ; recalculé et recoupé avec les lignes brutes.
- Diff de la copie datée sur 3 lignes au lieu de 2 : la borne de fin est écrite trois fois, le début vient d'`export_curseur`.
- Carte de la page 2 : un seul département dessiné sous Bretagne (relevé par l'utilisateur ; section 7).

### Tests et commits
- `make test-tout` de 15:50:05 à 15:50:56 : 485 + 79 + 5 = **569**, code retour 0 ; aucun code changé depuis `013cbd8`.
- Commits du 10/12 : celui de ce HANDOFF.
- État du dépôt : origin/main à 013cbd8 au début de la séance ; push prévu juste après ce commit, à vérifier par git ls-remote à la reprise.

## 0j. Archive du 2026-12-09, ruptures par carburant, chaîne du 09/12, page 2

Archive : le bloc 0 fait foi.

Spécification : `docs/journal/J11_spec.md` (sections 9b à 9e). Debrief : `docs/journal/J11.md` (section « 09/12 : ruptures par carburant, chaîne, page 2 »). Mesures : `docs/journal/J11_stop0/`. Toutes les heures de ce fichier sont en UTC ; « vers » : heure donnée par l'utilisateur, convertie depuis l'heure de Paris.

Chaîne du 09/12 en success (`PASS=86`, 11 comptes et 15 comptes territoriaux égaux aux attendus, mesure 9c à 0 min, mémoire du build relevée, maximum 2,658 Gio). Ruptures sous un carburant : cause établie (association par `commune_code`), corrigée par `vRupturesTemp` et `vRupturesTempAge`, garde et mutations MR1 à MR4, commit `ea305fc`. Page 2 construite, recoupée avec dbt sur 3 valeurs ; réglages de design à faire. Secret OAuth de `qlik-lecture` : créé le 07/12, expire le 31/12. Prochaine séance : réglages de la page 2, design de la page 1, page 3, captures et README (section 1).

### Reprise du 09/12
- `make pause` du 08/12 à 18:10:26 (FinishedAt 18:10:26 et 18:10:27) ; StartedAt 2026-12-09 07:26:46 (airflow), 07:26:40 (postgres) ; identifiants et images égaux à la section 2. HEAD égal à `origin/main` (`9a0222a`, `git ls-remote` à 07:31:26), dépôt propre.
- `collecte_flux` : rejeu `scheduled__2026-12-08T18:15` (07:26:53 à 07:27:11) puis `scheduled__2026-12-09T07:15` (07:27:12 à 07:27:21), success ; tous success jusqu'à 10:00. `chargement_bronze` : aucun rejeu.
- Mémoire d'airflow : 2,255 Gio, 139 PIDS (07:31:55). Mémoire avant le `make pause` du 08/12 : non relevée.

### Ruptures et carburant dans Qlik
- Bloc R (08:16, gold du 08/12, `J11_stop0/ruptures_association_gazole.sql`) : 3 081 et 975 ruptures temporaires en cours (témoins) ; 2 984 et 969 dans une commune qui a un prix gazole (valeurs de Qlik sous gazole) ; 267 et 134 en gazole ; 28 sans commune. Cause **établie** : `RupturesTemporaires` n'est reliée au modèle que par `commune_code`.
- Correction (option A, accord de l'utilisateur du 09/12) : variables `vRupturesTemp` et `vRupturesTempAge` (set analysis `rupture_carburant=p(carburant), carburant=, jour=, cle_carburant_jour=`). Qlik, gold du 08/12 : 267 et 134 sous gazole, 3 081 et 975 sans sélection. Limite : un `Count(rupture_id)` nu suit l'association par commune.
- Garde `test_ruptures_filtrees_par_carburant_de_la_rupture` : rouge sur le script de HEAD (copie hors dépôt), vert sur le dépôt ; MR1 à MR4 tuées. Commit `ea305fc`.

### Secret OAuth de `qlik-lecture`
- Créé le 2026-12-07, expire le 2026-12-31 (relevé par l'utilisateur) : 24 jours, H2 tenue. Connexion `databricks_carburant_gold` inutilisable après le 31/12 : captures avant.

### Chaîne réelle de 12:20
- Attendus fixés à 10:04:52 : 483 325 + 18 242 = 501 567 (`prix_flux`) et 46 691 + 1 019 = 47 710 (`station_etat_flux`), COUNT Postgres sur [2026-12-08 10:00, 2026-12-09 10:00[ (`J11_stop0/attendu_bronze.sql`) ; curseurs lus au 2026-12-08 10:00 ; `collecte_flux` de 07:45 à 09:45 en success.
- `chargement_bronze` de 12:20:00.72 à 12:21:33.17, success, attempt 1 (noms des logs).
- `transformation_dbt` `asset_triggered__2026-12-09T12:21:32.755571..._RFO1Ppws`, `construire` de 12:21:33.20 à 12:23:29.20, attempt 1 ; `Done. PASS=86 WARN=0 ERROR=0 SKIP=0 NO-OP=0 REUSED=0 TOTAL=86` (1 min 49,63 s) ; 0 ligne d'hôte dans les trois logs.
- Bronze relu à 12:35 : 501 567 et 47 710, doublons 0, max `collecte_ts` 2026-12-09 09:45:03.760 ; curseurs au 2026-12-09 10:00 (mis à jour à 12:20:54 et 12:21:27).
- Mémoire d'airflow : 67 relevés de 12:18:02 à 12:35:56 (`J11_stop0/memoire_20261209.txt`), premier 2,321 Gio, maximum 2,658 Gio à 12:23:11 (214 PIDS), dernier 2,39 Gio ; aucune alerte.

### 11 comptes (12:36 à 12:38, attendus recalculés puis relus)

| Table | Compte | Attendu | Relu |
|---|---|---|---|
| `dim_station` | lignes | 11 598 (`m4`, `versions_dim_services_tries`) | 11 598 |
| `dim_station` | stations | 9 870 | 9 870 |
| `fct_ruptures` | événements | 48 412 | 48 412 |
| `fct_ruptures` | stations | 9 001 | 9 001 |
| `fct_prix` | lignes | 501 567 | 501 567 |
| `fct_prix` | courantes | 34 633 | 34 633 |
| `fct_prix` | stations | 9 769 | 9 769 |
| `fct_prix` | non plausibles | 0 | 0 |
| `mart_prix_commune_jour` | jours | 24 | 24 |
| `mart_prix_commune_jour` | lignes | 497 589 | 497 589 |
| `mart_prix_commune_jour` | prix de station | 778 962 | 778 962 |

Sans attendu : 22 415 ruptures en cours, 542 versions sans commune, 5 560 communes, 822 lignes sans niveau de vie.

### 15 comptes territoriaux (12:38 et 12:39)

| Niveau | Lignes | Somme `nb_stations` | Jours | Jour max | Non publiables |
|---|---|---|---|---|---|
| departement | 13 677 | 778 962 | 24 | 2026-12-08 | 321 |
| france | 144 | 778 962 | 24 | 2026-12-08 | 0 |
| region | 1 801 | 778 962 | 24 | 2026-12-08 | 1 |

Relus égaux aux attendus sur les 15 valeurs ; 0 sans région, 0 sans département.

### Mesure 9c (12:39, gold de 12:23)
- Les quatre max à 2026-12-09 09:45:03.760120 ; écarts de 0 min (`J11_stop0/mesure_9c.sql`).

### Qlik, gold du 09/12 (relevé par l'utilisateur, vers 14:25)
- Chargement : Reference 1, Territoire 15 300, CommuneJour 497 589, CarburantJour 144 (`Count(DISTINCT cle_carburant_jour)`), Commune 34 920, RupturesTemporaires 2 886 ; 0 clé synthétique.
- `vRupturesTemp` et `vRupturesTempAge` : 2 886 et 804 sans sélection, 246 et 114 sous gazole (égaux au bloc Q7 de 14:17) ; anciens KPI 2 794 et 799 sous gazole ; jour max 08/12.

### Page 2 (relevé par l'utilisateur)
- Feuille « Territoires et pouvoir d'achat » : filtres `carburant` et `region_nom` ; KPI écart de plein (P90 moins P10, 50 L) ; KPI ruptures temporaires de moins de 7 jours ; nuage commune (niveau de vie, prix du jour, stations ; densité au niveau France, bulles sous une région) ; barres de l'écart par département ; carte des ruptures par département (code, Custom 'France', Level 2).
- Contrôle `J11_stop0/page2_controles.sql` (14:31, gold du 09/12) : 96 départements publiables, écart max 16,90 € (73), 114 ruptures gazole de moins de 7 jours dont 1 sans département, maximum départemental 16 (68), 5 501 communes du nuage. Qlik sous gazole : 16,90 €, Savoie, 114 (égaux) ; carte (68, 16) et nuage (5 501) non relevés.
- Sous Centre-Val de Loire : barres et KPI filtrés (`territoire_code=p(departement_code)`).

### Écarts du jour (détail dans `J11.md` et `learnings.md`)
- Consigne « n'enregistre pas encore » le script : fichier enregistré avant Q1, arrêt de CC ; rouge fait sur une copie du script de HEAD.
- MR4 survivante au premier test (motif `jour=,` contenu dans `cle_carburant_jour=,`) ; motif ancré, MR4 rouge.
- Rapport Q : fins de ligne mal comptées (`od | grep`), corrigé par un comptage Python.
- Deux lignes « lance a » dans le relevé mémoire, une seule boucle a écrit : cause inconnue.
- KPI de variable vide (« - ») : bloc `LET` absent du script, collé puis rechargé.

### Tests et commits
- `make test-tout` de 14:23:30 à 14:24:26 : 485 + 79 + 5 = **569**, code retour 0 (79 = 78 + test des ruptures).
- Commits du 09/12 : `ea305fc`, plus celui de ce HANDOFF.
- État du dépôt : origin/main à 9a0222a au début de la séance ; push prévu juste après ce commit, à vérifier par git ls-remote à la reprise.

## 0k. Archive du 2026-12-08, relecture de 8e382e5, chaîne du 08/12, GRANT versionnés, script Qlik, page 1

Archive : le bloc 0 fait foi.

Spécification : `docs/journal/J11_spec.md` (sections 9b à 9e). Debrief : `docs/journal/J11.md` (section « 08/12 : relecture de 8e382e5, chaîne, GRANT, script Qlik, page 1 »). Mesures : `docs/journal/J11_stop0/`. Toutes les heures de ce fichier sont en UTC ; « vers » : heure donnée par l'utilisateur, convertie depuis l'heure de Paris.

Chaîne du 08/12 en success (`PASS=86`, 11 comptes et 15 comptes territoriaux égaux aux attendus, mesure 9c à 0 min ; mémoire du build non relevée). Trois renvois de blocs corrigés. GRANT de `qlik-lecture` versionnés avec leur garde ; script `qlik/chargement.qvs` versionné avec sa garde ; page 1 égale au contrôle dbt (gazole). Prochaine séance : secret OAuth, page 2 (lien ruptures et carburant d'abord), page 3, captures et README (section 1).

### Reprise du 08/12
- `make reprise` vers 07:24 UTC (premier, démarrage des conteneurs, StartedAt 07:24:11), OK au troisième à 10:53 UTC (relevé par l'utilisateur). StartedAt 2026-12-08 07:24:11 (airflow), 07:24:06 (postgres) ; FinishedAt 2026-12-07 16:54:30 et 16:54:31 (`make pause` de 16:54:30). Identifiants égaux à la section 2.
- `collecte_flux` : rejeu `scheduled__2026-12-07T17:00` (07:24:19 à 07:24:35) puis `scheduled__2026-12-08T07:15` (07:24:36 à 07:24:44), success ; tous success jusqu'à 11:15. `chargement_bronze` : aucun rejeu le 08/12.
- Mémoire d'airflow : 2,329 Gio, 140 PIDS (11:17:24).

### Relecture de 8e382e5
- HEAD égal à `origin/main` (`8e382e5`, `git ls-remote` à 11:16). Diff de HANDOFF.md : 17 lignes « bloc 0 » retirées, 19 ajoutées ; renumérotation cohérente.
- Trois renvois déjà faux avant 8e382e5, recopiés : « Points ouverts hors J5 », calcul de freshness, incident du 12/11 (renvoyé à `learnings.md`, 2026-11-12). Corrigés par le commit `6e8eb97`.
- 16 renvois vers un bloc archivé contrôlés (nombre recompté par `grep -c`), tous présents dans le bloc cité.

### Chaîne réelle de 12:20
- Attendus fixés à 11:18:35 : 467 680 + 15 645 = 483 325 (`prix_flux`) et 45 283 + 1 408 = 46 691 (`station_etat_flux`), COUNT Postgres sur [2026-12-07 10:00, 2026-12-08 10:00[ ; curseurs lus au 2026-12-07 10:00.
- `chargement_bronze` de 12:20:00.36 à 12:21:31.80, success, tentative 1 ; par table : appel 1 `ok` (24 fenêtres, 14 vides, 10 fichiers), appel 2 `rien_a_faire`. `controler` : 483 325 et 46 691, doublons 0.
- `transformation_dbt` `asset_triggered__2026-12-08T12:21:30.703701..._05Y5xoVr` de 12:21:31.83 à 12:23:30.67, success, attempt 1 ; `Done. PASS=86 WARN=0 ERROR=0 SKIP=0 NO-OP=0 REUSED=0 TOTAL=86` ; 0 ligne d'hôte dans les trois logs.
- Bronze relu à 12:55 : 483 325 et 46 691, doublons 0, max `collecte_ts` 2026-12-08 09:45:00.759 ; curseurs au 2026-12-08 10:00 (mis à jour à 12:20:55 et 12:21:25).
- Mémoire d'airflow pendant le build : **non relevée** (bloc de surveillance non lancé) ; 2,394 Gio à 12:54:31.

### 11 comptes (12:56 à 12:58, attendus recalculés puis relus)

| Table | Compte | Attendu | Relu |
|---|---|---|---|
| `dim_station` | lignes | 11 591 (`m4`, `versions_dim_services_tries`) | 11 591 |
| `dim_station` | stations | 9 870 | 9 870 |
| `fct_ruptures` | événements | 47 936 | 47 936 |
| `fct_ruptures` | stations | 8 998 | 8 998 |
| `fct_prix` | lignes | 483 325 | 483 325 |
| `fct_prix` | courantes | 34 613 | 34 613 |
| `fct_prix` | stations | 9 766 | 9 766 |
| `fct_prix` | non plausibles | 0 | 0 |
| `mart_prix_commune_jour` | jours | 23 | 23 |
| `mart_prix_commune_jour` | lignes | 476 707 | 476 707 |
| `mart_prix_commune_jour` | prix de station | 746 020 | 746 020 |

Sans attendu : 22 618 ruptures en cours, 507 versions sans commune, 5 560 communes, 787 lignes sans niveau de vie.

### 15 comptes territoriaux (12:57 et 12:58, `J11_stop0/attendu_territoire*.sql` puis `relu_territoire.sql`)

| Niveau | Lignes | Somme `nb_stations` | Jours | Jour max | Non publiables |
|---|---|---|---|---|---|
| departement | 13 107 | 746 020 | 23 | 2026-12-07 | 303 |
| france | 138 | 746 020 | 23 | 2026-12-07 | 0 |
| region | 1 726 | 746 020 | 23 | 2026-12-07 | 1 |

Relus égaux aux attendus sur les 15 valeurs ; 0 sans région, 0 sans département.

### Mesure 9c (12:58, gold de 12:23)
- max(`premiere_observation_ts`) de `fct_prix` = max(`derniere_observation_ts`) de `fct_ruptures` = max(`collecte_ts`) du bronze (prix et états) = 2026-12-08 09:45:00.759973 ; écarts de 0 min. Requête archivée : `J11_stop0/mesure_9c.sql`.

### GRANT versionnés
- `databricks/grants_qlik_lecture.sql` (3 GRANT sur `<QLIK_APPLICATION_ID>`, fichier de référence exécuté à la main, jamais par make) et `databricks/tests/test_grants_qlik.py` (aucun UUID, exactement les 3 GRANT), dans `make test-bootstrap`.
- Mutations hors dépôt MG1 (UUID), MG2 (4e GRANT), MG3 (SELECT sur bronze au lieu de gold) : chacune rougit le seul test visé.
- Commits `f7edb79` et `3ed741a`.

### Script Qlik et page 1
- `qlik/chargement.qvs` (écrit par l'utilisateur) : connexion nommée `databricks_carburant_gold` seule, lecture de `carburant_gold` seule. Comptes au chargement de la v0 (relevé par l'utilisateur) : Reference 1, Territoire 14 667, CommuneJour 476 707, CarburantJour 138, Commune 34 920, RupturesTemporaires 3 081 ; 0 clé synthétique. Contrôle dbt `J11_stop0/ruptures_temporaires_qlik.sql` (15:13) : 3 081 en cours temporaires, 975 de moins de 7 jours.
- Garde `qlik/tests/test_chargement_qvs.py` (aucun secret ni hôte, connexion nommée seule, lecture de gold seule), dans `make test-bootstrap` ; mutations MQ1 à MQ3 : chacune rougit le seul test visé (premier essai refait, copies mal construites). Commits `fa67844` et `8d1df47`.
- v1 du script (réglages français, champs de carte par code, variables des mesures de la page 1) : non commitée au moment de l'écriture de ce HANDOFF, 3 tests verts.
- Page 1 (relevé par l'utilisateur) : gazole 2,010 €, plein de 50 l 100,50 €, -2,5 % (fenêtres de 7 jours contre 5 jours ; sous-titre de la variation lisible, « 7 j contre 5 j »), 96 départements (D3) ; égaux au contrôle `J11_stop0/page1_controles.sql` (16:22). Sélection en mode Replace (« Always one selected value » non trouvé), action « gazole » à l'ouverture ; légende de la carte réglée par la mesure principale « Prix médian départemental (€/L) » (relevé par l'utilisateur).
- Sous gazole, KPI ruptures 2 984 et 969 au lieu de 3 081 et 975 (hypothèse : association par `commune_code`, section 7).

### Écarts du jour (détail dans `J11.md` et `learnings.md`)
- Bloc de surveillance de 12:20 non lancé (bloc de relecture lancé à 12:21) : mémoire du build non relevée.
- Rapport : 17 renvois annoncés pour 16 ; bloc CC sans le contenu des fichiers ; KPI de test sans « = » (cause : hypothèse).

### Tests et commits
- `make test-tout` de 17:33:25 à 17:34:22 : 485 + 78 + 5 = **568**, code retour 0 (78 = 73 + 2 GRANT + 3 script Qlik).
- Commits du 08/12 : `6e8eb97`, `f7edb79`, `3ed741a`, `fa67844`, `8d1df47`, plus celui de ce HANDOFF.
- État du dépôt : origin/main à 8e382e5 au début de la séance ; push prévu juste après ce commit, à vérifier par git ls-remote à la reprise.

## 0l. Archive du 2026-12-07, refus de l'entrepôt, rattrapage, chaîne du 07/12, L10, H8, L9

Archive : le bloc 0 fait foi.

Spécification : `docs/journal/J11_spec.md` (sections 9b à 9e ; 9e : H8 et H2 réalisée). Debrief : `docs/journal/J11.md` (sections « 02/12 au 07/12 : refus de l'entrepôt, rattrapage, chaîne du 07/12 » et « 07/12 après-midi : L10, H8, qlik-lecture, L9 »). Toutes les heures de ce fichier sont en UTC ; « vers » : heure donnée par l'utilisateur, convertie depuis l'heure de Paris.

Chaîne du 07/12 en success (`PASS=86`, 11 comptes et 15 comptes territoriaux égaux aux attendus, mesure 9c à 0 min). H8 décidée (localisation par code). `qlik-lecture` créé avec ses droits ; L9 passé (455 920 lu par Qlik, bronze refusé). Prochaine séance : durée du secret, GRANT versionnés, `qlik/chargement.qvs`, pages 1 à 3 (section 1).

### 02/12 au 06/12 (heures des runs relues le 07/12 par `list-runs`)
- 02/12 et 03/12 : `chargement_bronze` failed, de 12:20:00 à 12:25:07 chaque jour (ErreurBootstrap, BadRequest, BAD_REQUEST, relevé par l'utilisateur). Refus levé le 03/12 entre 12:25 et 12:56 : démarrage depuis l'interface OK, `make lire-bronze` 386 592 et 40 844, `make bootstrap-controles` 3 OK (relevé par l'utilisateur). Cause **inconnue** (`learnings.md`).
- 04/12 : `chargement_bronze` success de 12:20:00 à 12:23:30, rattrapage de 72 fenêtres en un run (3 appels : 48, 24, `rien_a_faire`) ; `transformation_dbt` `_88xFp8WQ` success de 12:23:30 à 12:25:28 ; `PASS=86`, 11 et 15 comptes égaux aux attendus, bronze 434 236 et 43 237, `mart_prix_commune_jour` 392 879, mesure 9c à 0 min (relevé par l'utilisateur).
- 04/12 : principal de service `qlik-lecture` créé, Delete et Status présents, aucun secret (relevé par l'utilisateur).
- 05/12 : `chargement_bronze` success (12:20:00 à 12:21:36), `transformation_dbt` `_7hLTTfAf` success (12:21:36 à 12:23:33) ; 06/12 : success (12:20:00 à 12:21:39), `_N7knYhbz` success (12:21:39 à 12:23:37). Comptes des 05/12 et 06/12 non relus.
- `collecte_flux` : 30 runs le 05/12, 33 le 06/12, 9 le 07/12 au relevé de 10:08, tous success.

### Reprise du 07/12 (10:07 à 10:10)
- `make reprise` OK (relevé par l'utilisateur). HEAD `b445e3a` égal à `origin/main` (`git ls-remote`), dépôt propre.
- Identifiants égaux à la section 2 ; FinishedAt 2026-12-06 16:13:59 (les deux) ; StartedAt 2026-12-07 08:09:35 (airflow), 08:09:29 (postgres).
- Mémoire d'airflow : 2,245 Gio, 141 PIDS. `make bootstrap-controles` de 10:08:33 à 10:09:41 : 3 OK, code 0.

### Chaîne réelle de 12:20
- Attendus fixés à 10:10:08 : 456 186 + 11 494 = 467 680 (`prix_flux`) et 44 369 + 914 = 45 283 (`station_etat_flux`), COUNT Postgres sur [2026-12-06 10:00, 2026-12-07 10:00[.
- `chargement_bronze` de 12:20:00.94 à 12:21:31.07, success, tentative 1 ; par table : appel 1 `ok` (24 fenêtres, 15 vides, 9 fichiers), appel 2 `rien_a_faire`. `controler` : 467 680 et 45 283.
- `transformation_dbt` `asset_triggered__2026-12-07T12:21:30.252238..._F0vrt1OI` de 12:21:31.06 à 12:23:29.03, success, attempt 1 ; `Done. PASS=86 WARN=0 ERROR=0 SKIP=0 NO-OP=0 REUSED=0 TOTAL=86` ; 0 ligne d'hôte dans les trois logs.
- Bronze relu à 12:35:35 : 467 680 et 45 283, doublons 0, max `collecte_ts` 2026-12-07 09:45:02.229 ; curseurs au 2026-12-07 10:00 (mis à jour à 12:20:57 et 12:21:24).
- Mémoire d'airflow : 53 relevés de 12:19:06 à 12:34:55, premier 2,323 Gio, maximum 2,695 Gio à 12:23:26 (215 PIDS), dernier 2,325 Gio ; aucune alerte.

### 11 comptes (12:36 à 12:38, attendus recalculés puis relus)

| Table | Compte | Attendu | Relu |
|---|---|---|---|
| `dim_station` | lignes | 11 587 (`m4`, `versions_dim_services_tries`) | 11 587 |
| `dim_station` | stations | 9 869 | 9 869 |
| `fct_ruptures` | événements | 47 256 | 47 256 |
| `fct_ruptures` | stations | 8 990 | 8 990 |
| `fct_prix` | lignes | 467 680 | 467 680 |
| `fct_prix` | courantes | 34 600 | 34 600 |
| `fct_prix` | stations | 9 765 | 9 765 |
| `fct_prix` | non plausibles | 0 | 0 |
| `mart_prix_commune_jour` | jours | 22 | 22 |
| `mart_prix_commune_jour` | lignes | 455 920 | 455 920 |
| `mart_prix_commune_jour` | prix de station | 713 414 | 713 414 |

Sans attendu : 22 911 ruptures en cours, 477 versions sans commune, 5 559 communes, 753 lignes sans niveau de vie.

### 15 comptes territoriaux (12:38, `J11_stop0/attendu_territoire*.sql` puis `relu_territoire.sql`)

| Niveau | Lignes | Somme `nb_stations` | Jours | Jour max | Non publiables |
|---|---|---|---|---|---|
| departement | 12 537 | 713 414 | 22 | 2026-12-06 | 286 |
| france | 132 | 713 414 | 22 | 2026-12-06 | 0 |
| region | 1 651 | 713 414 | 22 | 2026-12-06 | 1 |

Relus égaux aux attendus sur les 15 valeurs ; 0 sans région, 0 sans département.

### Mesure 9c (12:38, gold de 12:23)
- max(`premiere_observation_ts`) de `fct_prix` = max(`derniere_observation_ts`) de `fct_ruptures` = max(`collecte_ts`) du bronze (prix et états) = 2026-12-07 09:45:02.229944 ; écarts de 0 min. `count(*)` de `mart_prix_commune_jour` à 12:38:57 : 455 920 (référence de L9).

### Qlik, après-midi du 07/12 (relevé par l'utilisateur)
- L10 (vers 14:04 à 14:38) : app `test_carte_l10`, 8 départements pièges (01, 16, 17, 2A, 42, 44, 59, 75), code en `Text()`. Couches A (`nom_dep`) et B (`dep_code`), portée Custom, pays 'France', Level 2 : 8 sur 8 ; pays saisi sans apostrophes : A et B vides (`learnings.md`). Couche A2 (`nom & ', France'`, portée Auto) : « Loire, France » non dessinée sur le 42, grande zone à l'ouest (hypothèse, section 7).
- H8 (accord du 07/12, `J11_spec.md` 9e) : localisation par code (`territoire_code`), portée Custom 'France', Level 2 pour les départements ; sans contours open data ; « nom, France » écartée. Provisoire : 96 départements et 13 régions (code, Level 1) à vérifier à la page 1 ; repli des régions par nom avec portée France.
- `qlik-lecture` (vers 14:45 à 15:15) : Databricks SQL access seul (Workspace access et Consumer access décochés, aucune case héritée) ; GRANT USE CATALOG sur `workspace`, USE SCHEMA et SELECT sur `workspace.carburant_gold` à l'Application ID ; SHOW GRANTS après : catalogue 2 lignes, `carburant_gold` 2 lignes, `carburant_bronze` 0 ; Can use sur l'entrepôt.
- L9 (vers 16:39 à 16:43) : connexion `databricks_carburant_gold` (espace personnel, OAuth M2M), secret créé (durée et expiration non relevées) ; app `test_l9` : `count(*)` de `mart_prix_commune_jour` = 455 920, égal au relu de 12:38:57 ; `workspace.carburant_bronze.prix_flux` refusé : « ERROR [42S02] [Qlik][SQLEngine] (31740) Table or view not found » (hypothèse sur le message, section 7).

### Tests et commits
- `make test-tout` de 16:48:09 à 16:49:12 : 485 + 73 + 5 = **563**, code retour 0 (attendu 563 : aucun code modifié depuis le 01/12).
- Aucun code modifié depuis le 01/12 ; seul commit prévu : ce HANDOFF.
- État du dépôt : origin/main à b445e3a au début de la séance ; push prévu juste après ce commit, à vérifier par git ls-remote à la reprise.

## 0m. Archive du 2026-12-01, J11 5.3 et chaîne à 6 modèles

Archive : le bloc 0 fait foi.

Spécification : `docs/journal/J11_spec.md` (sections 9b, 9c, 9d). Debrief : `docs/journal/J11.md` (section « 01/12 mutations, 5.3 et chaîne à 6 modèles »). Mesures : `docs/journal/J11_stop0/`. Toutes les heures de ce fichier sont en UTC.

Mutations M1 à M5 du mart territorial faites (5 tuées). J11 5.3 est déployée : `int_prix__station_jour` et `mart_prix_territoire_jour` sont dans `SELECTION_CHAINE` (commit `aeef108`) ; la chaîne de 12:20 a construit 6 modèles, `PASS=86`, 11 comptes et 15 comptes territoriaux égaux aux attendus. Mesure 9c faite (écart 0 min). Qlik 4b commencé (essai ouvert, L10 en partie). Prochaine séance : L10, décision H8, `qlik-lecture`, L9 (section 1).

### Reprise du 01/12
- HEAD `982f09a` égal à `origin/main`, dépôt propre ; `make reprise` verdict OK ; identifiants égaux à la section 2, StartedAt 06:48:50 (airflow) et 06:48:44 (postgres).
- Trou de collecte du 30/11 après 16:45 au 01/12 06:48 ; runs repris `scheduled__2026-11-30T17:00` et `scheduled__2026-12-01T06:45`, success tous deux ; aucun rejeu de `chargement_bronze`.
- Mémoire d'airflow : 2,385 Gio à 08:16 (`make reprise`), 141 PIDS.

### Mutations M1 à M5 de `mart_prix_territoire_jour` (rapport de 08:44)
- Copie C hors dépôt (empreinte égale au dépôt), témoin `PASS=3`, une sous-copie par mutation ; chacune rouge sur son seul test prévu, le diff porte la valeur mutée.

| Mutation | Test rouge (seul) | Attendu puis obtenu |
|---|---|---|
| M1 | `territoire_medianes_france_region_departement` | france 1.8500 devient 1.9000 |
| M2 | `territoire_seuil_publiable` | département 85 False devient True |
| M3 | `territoire_deciles_et_plein` | 12.00 devient 9.60 (3 lignes) |
| M4 | `territoire_medianes_france_region_departement` | région 52 1.8000 devient 1.8500 |
| M5 | `territoire_seuil_publiable` | département 44 True devient False |

### J11 5.3 (commit `aeef108`)
- Rouge : `make test` 1 failed, 484 passed (`test_commande_build_des_modeles_de_la_chaine`). Vert : 485 passed à 09:39:13 ; import contrôlé, `list-import-errors` « No data found ».
- Mutations MS1 et MS2 (conteneur jetable) : seul `test_commande_build_des_modeles_de_la_chaine` rouge (1 failed, 484 passed chacune) ; empreinte d'`ingestion` égale avant et après.
- Décision dans `J11_spec.md`, section 9d. Docstring de `taches_dbt.py` mise à jour (commit `1aed3fd`).

### Chaîne réelle de 12:20
- Attendus fixés à 10:05:52 : 369 307 + 17 285 = 386 592 (`prix_flux`) et 39 311 + 1 533 = 40 844 (`station_etat_flux`), COUNT Postgres sur [2026-11-30 10:00, 2026-12-01 10:00[.
- `dbt ls` avant la chaîne : 86 nœuds (6 modèles, 55 tests de données, 25 unit tests).
- `chargement_bronze` de 12:20:00.655 à 12:21:28.94, success ; `transformation_dbt` `asset_triggered__2026-12-01T12:21:28.325247..._M7Fg4Rim`, `construire` de 12:21:28.97 à 12:23:21.57 (1 min 53 s, contre 1 min 37 s le 30/11 avec 4 modèles), success, attempt 1.
- Log de `construire` : `Done. PASS=86 WARN=0 ERROR=0 SKIP=0 NO-OP=0 REUSED=0 TOTAL=86`, 0 ligne d'hôte.
- Bronze relu à 12:24 : 386 592 et 40 844, doublons 0, max `collecte_ts` 2026-12-01 09:45:01.753 ; curseurs au 2026-12-01 10:00 (mis à jour à 12:20:53 et 12:21:23).
- Mémoire d'airflow : 30 relevés de 12:19:33 à 12:27:26, maximum 2,734 Gio à 12:23:05 (212 PIDS), premier et dernier 2,324 Gio ; aucune alerte.

### 11 comptes (12:24 à 12:26, attendus recalculés puis relus)

| Table | Compte | Attendu | Relu |
|---|---|---|---|
| `dim_station` | lignes | 11 554 (`m4`, `versions_dim_services_tries`) | 11 554 |
| `dim_station` | stations | 9 863 | 9 863 |
| `fct_ruptures` | événements | 44 429 | 44 429 |
| `fct_ruptures` | stations | 8 971 | 8 971 |
| `fct_prix` | lignes | 386 592 | 386 592 |
| `fct_prix` | courantes | 34 520 | 34 520 |
| `fct_prix` | stations | 9 754 | 9 754 |
| `fct_prix` | non plausibles | 0 | 0 |
| `mart_prix_commune_jour` | jours | 16 | 16 |
| `mart_prix_commune_jour` | lignes | 329 822 | 329 822 |
| `mart_prix_commune_jour` | prix de station | 513 797 | 513 797 |

Sans attendu : 22 429 ruptures en cours, 332 versions sans commune, 5 557 communes, 541 lignes sans niveau de vie.

### 15 comptes territoriaux (12:26, `J11_stop0/attendu_territoire*.sql` puis `relu_territoire.sql`)

| Niveau | Lignes | Somme `nb_stations` | Jours | Jour max | Non publiables |
|---|---|---|---|---|---|
| departement | 9 117 | 513 797 | 16 | 2026-11-30 | 206 |
| france | 96 | 513 797 | 16 | 2026-11-30 | 0 |
| region | 1 201 | 513 797 | 16 | 2026-11-30 | 1 |

Relus égaux aux attendus sur les 15 valeurs ; 0 sans région, 0 sans département.

### Mesure 9c (12:26, gold de 12:23)
- max(`premiere_observation_ts`) de `fct_prix` = max(`derniere_observation_ts`) de `fct_ruptures` = max(`collecte_ts`) du bronze (prix et états) = 2026-12-01 09:45:01.753 ; écarts de 0 min. Décision validée par l'utilisateur : référence gardée, page 3 « données arrêtées au » (`J11_spec.md`, 9c).

### Qlik 4b (partiel)
- L8 [fait, relevé par l'utilisateur] : essai ouvert vers 10:30 UTC, tenant région fr, 30 jours restants le 01/12 (fin vers le 31/12) ; adresse e-mail dédiée créée (adresse principale refusée par le formulaire).
- L10 [fait en partie] : app `test_carte_l10`, données inline ; codes de département et de région placés aux États-Unis ; noms avec « , France » : 3 régions sur 3 dessinées ; départements : zones visibles en France, compte par couche non relevé.
- Connecteur Databricks : OAuth 2.0 avec Auth Flow, Client ID et Client Secret (M2M), plus les champs Host name, Port 443, Catalog, Schema, HTTP Path ; aucune connexion enregistrée.
- H8 proposée (localisation par `territoire_nom & ', France'`, sans contours open data), à valider.
- Non fait : principal de service `qlik-lecture`, L9.

### Écarts du jour (détail dans `J11.md` et `learnings.md`)
- MS1 : sortie de `make test` filtrée sur « warn », ligne de total perdue (« 7 warnings ») ; MS1 relancée (`learnings.md`).
- `-w /opt/airflow/project` ajouté sans consigne à un `docker compose exec` : chemin converti par Git Bash, rien exécuté ; commande relancée telle que donnée.
- Réveil de 12:22 : il a eu lieu (contrôle à 12:22:07, transcription) ; silence vu côté utilisateur, cause inconnue.

### Tests et commits
- `make test` 485 passed (09:39, puis 14:05 après la docstring) ; `make test-tout` de 16:03:10 à 16:04:17 : 485 + 73 + 5 = **563**, code retour 0.
- Commits du 01/12 : `aeef108` `feat(ingestion): mart territorial dans la chaîne dbt`, `1aed3fd` `docs(ingestion): docstring de la chaîne dbt`, puis le commit de ce HANDOFF.
- État du dépôt : origin/main à 982f09a au début de la séance ; push prévu juste après ce commit, à vérifier par git ls-remote à la reprise.

## 0n. Archive du 2026-11-30, J11 L7c, 5.1 et 5.2

Archive : le bloc 0 fait foi.

Spécification : `docs/journal/J11_spec.md` (sections 9b et 9c ; 9c fait foi sur 5.1). Debrief : `docs/journal/J11.md` (sections « 30/11 L7c et 5.1 » et « 30/11 5.2 »). Mesures : `docs/journal/J11_stop0/`. Toutes les heures de ce fichier sont en UTC.

L7c est mesuré et le filtre d'âge décidé (9c). J11 5.1 est déployée : la vue `carburant_silver.int_prix__station_jour` porte F3, F5, F8, F9 et la commune connue ; `mart_prix_commune_jour` la lit, contenu prouvé inchangé. J11 5.2 est construite : `carburant_gold.mart_prix_territoire_jour` (commit `6c54dd5`), comptes égaux aux attendus ; mutations non faites, table hors chaîne jusqu'à 5.3. Prochaine séance : mutations, mesure 9c, puis 5.3 (section 1).

### Reprise du 30/11
- Trous de collecte : du 27/11 16:00 au 29/11 19:52 (environ 52 h ; run repris `scheduled__2026-11-27T16:15` en success à 19:52:25, garde-fou des 30 % passé) et du 29/11 22:45 au 30/11 06:22 (`make pause` ; run repris à 06:22:03, success).
- StartedAt 06:21:54 (airflow) et 06:21:48 (postgres), identifiants égaux à la section 2 ; mémoire d'airflow 2,34 Gio à la reprise.
- 29/11 : deux rejeux de `chargement_bronze` (`scheduled__2026-11-28T12:20` de 19:52:25 à 19:54:38, `scheduled__2026-11-29T12:20` de 19:54:38 à 19:54:44) et deux runs `transformation_dbt` en série (19:54:38 à 19:56:15, puis 19:56:15 à 19:57:41), tous en success ; cause du double rejeu inconnue (section 7).

### L7c (gold du 29/11, `ref_t` 2026-11-27 16:00 ; `J11_stop0/L7c.md`)
- 2 581 ruptures temporaires en cours ; âge médian 200 jours ; 1 510 (58,5 %) à 90 jours ou plus ; 453 à moins de 7 jours ; 720 à moins de 30 jours.
- Décision (9c) : filtre d'âge calculé dans Qlik (référence = max(`premiere_observation_ts`) de `fct_prix`), seuil en variable du script, 7 jours par défaut, 30 en option ; aucun changement de dbt ; écart de la référence avec le dernier passage réel à mesurer en 5.2.

### Chaîne réelle de 12:20
- Attendus fixés à 10:57 : 347 047 + 22 260 = 369 307 (`prix_flux`) et 37 849 + 1 462 = 39 311 (`station_etat_flux`), COUNT Postgres sur [2026-11-29 17:00, 2026-11-30 10:00[.
- `chargement_bronze` de 12:20:00 à 12:21:11 ; `transformation_dbt` `asset_triggered__2026-11-30T12:21:11..._FcbPwuH1` de 12:21:11 à 12:22:48, success.
- Bronze relu à 12:34 : 369 307 et 39 311, doublons 0, max `collecte_ts` 2026-11-30 09:45:03.107 ; curseurs au 2026-11-30 10:00 (relus à 15:26, mis à jour à 12:20:45 et 12:21:06).
- 11 comptes relus de 13:13 à 13:14 égaux aux attendus recalculés : `dim_station` 11 545 lignes et 9 861 stations ; `fct_ruptures` 43 733 événements et 8 965 stations ; `fct_prix` 369 307 lignes, 34 499 courantes, 9 750 stations, 0 non plausible ; `mart_prix_commune_jour` 15 jours (max 27/11), 308 990 lignes, 481 206 prix de station. Sans attendu : 22 892 ruptures en cours, 298 versions sans commune, 5 556 communes, 506 lignes sans niveau de vie.
- Mémoire d'airflow pendant le build : non relevée.

### J11 5.1 (commit `3f0e321`)
- Copie hors dépôt : 6 unit tests rouges sur un squelette, verts sur le SQL repris des CTE `versions` à `hors_rupture` ; given identiques à ceux du mart. Mutations MM1b, MM2, MM3, MM5 sur l'intermediate et MM4 sur le mart : chacune rouge sur son seul test.
- Déploiement (12:34 à 12:40) : empreinte du mart avant (n 308 990, s 481 206, j 15, jmax 2026-11-27, h 337479193368) ; build de l'intermediate `PASS=13` (vue, 6 unit tests, unique sur (jour, station_id, carburant), 5 not_null) ; `except all` dans les deux sens entre le mart déployé et le SQL compilé du nouveau mart à 0 ligne ; build du mart `PASS=10` (16 nœuds avant, 10 après) ; empreinte après égale sur les 5 valeurs ; garde 5 passed.
- `int_prix__station_jour` n'est pas dans la sélection de `transformation_dbt` : la vue sert chaque jour, ses 12 tests ne tournent qu'en séance (5.3).

### J11 5.2 (commit `6c54dd5`, après-midi du 30/11)
- TDD dans une copie hors dépôt (scratchpad, `j11_52`) : 3 unit tests rouges sur un squelette (sortie vide), verts sur le SQL ; attendus (`J11_stop0/attendu_territoire*.sql`, 16:09) : 481 206 prix de station (égal au mart des communes), 15 jours, max 27/11, 0 sans région ni département.
- Recopie de 4 fichiers (`diff -r` vide) ; `ls` 18 nœuds ; build de 16:10:35 à 16:11:13, `PASS=18 WARN=0 ERROR=0`.
- 15 comptes relus égaux aux attendus (`relu_territoire.sql`) : lignes 90 (france), 1 126 (region), 8 547 (departement) ; somme de `nb_stations` 481 206 à chaque niveau ; non publiables 0, 1, 191.
- Écart : apostrophes de `ref('...')` dans la requête sur une ligne passée à `make dbt ... --inline` (chaîne du shell fermée) ; version sur une ligne passée par `tr "'" '"'` (`learnings.md`).
- Mutations M1 à M5 non faites (section 1) ; table figée au build du 30/11 16:11 jusqu'à 5.3.

### Écarts du jour (détail dans `J11.md` et `learnings.md`)
- Bloc L7c non autosuffisant (renvoi à un message du chat) : arrêt et question.
- Consigne MM4 « `percentile_cont` » au lieu de `percentile` : mutation de `J9.md` appliquée.
- Backticks retirés du SQL compilé pour la requête `show` (sens inchangé).
- 5.2 : apostrophes de `ref()` dans la requête sur une ligne (voir ci-dessus).

### Tests et commits
- `make test-tout` : 485 + 73 + 5 = **563** (13:17:05 à 13:17:57, code retour 0), puis de nouveau **563** après 5.2 (16:12:03 à 16:12:54, code retour 0).
- Commits du 30/11 : `3f0e321` `refactor(dbt): prix de station du jour en intermediate`, `d0067e7` (HANDOFF du matin, poussé), `6c54dd5` `feat(dbt): mart des prix par territoire`, puis le commit de ce HANDOFF.
- État du dépôt : origin/main à d0067e7 au début de la séance ; commits 6c54dd5 et celui de ce HANDOFF ; push prévu juste après ce commit, à vérifier par git ls-remote à la reprise.

## 0o. Archive du 2026-11-27, J11 STOP 0 4a

Archive : le bloc 0 fait foi.

Spécification : `docs/journal/J11_spec.md` (la section 9b fait foi). Debrief : `docs/journal/J11.md` (section « 27/11 STOP 0 4a »). Mesures : `docs/journal/J11_stop0/`. Toutes les heures de ce fichier sont en UTC.

Le STOP 0 4a est fait et ses décisions sont écrites en 9b (accord de l'utilisateur du 27/11). Aucun code modifié le 27/11. Prochaine séance : L7c, puis J11 5.1 (section 1).

### Reprise du 27/11
- 07:37 : `make reprise` (pile arrêtée depuis le 26/11) EN ATTENTE, puis OK à 09:28 ; identifiants égaux à la section 2, StartedAt 07:38:00 (airflow) et 07:37:54 (postgres) ; `origin/main` à `cccb51b` (`git ls-remote`).
- Premier run repris (`scheduled__2026-11-26T14:15`, 07:38:07) en success : 10 240 prix insérés, 281 états changés ; garde-fou des 30 % non déclenché.

### STOP 0 4a (09:28 à 11:03, gold du 26/11, J = 2026-11-25)
- L1 : `int_prix__station_jour` reprendra le périmètre du CTE `hors_rupture` de `mart_prix_commune_jour`.
- U : grain (station, carburant, jour) unique (414 458 lignes). L2 : 0 prix de station sans département ou région. L3 : seuil 5, 14 couples départementaux masqués. L4, L5 : H6 et H4 confirmées. L6 : 13 jours exploitables non consécutifs. L7, L7b : 22 065 ruptures en cours dont 19 472 définitives et 2 593 temporaires.
- Décisions (9b) : principal de service `qlik-lecture` créé le jour de 4b ; `territoire_min_stations: 5` ; fenêtres calendaires pour la hausse récente ; test d'égalité France = départements = régions ; page 2 sur les ruptures temporaires seulement.

### Chaîne réelle de 12:20
- Attendus fixés à 11:45 : 322 600 + 19 863 = 342 463 (`prix_flux`) et 36 948 + 609 = 37 557 (`station_etat_flux`), COUNT Postgres sur [2026-11-26 10:00, 2026-11-27 10:00[.
- `chargement_bronze` de 12:20:01 à 12:21:26 ; `transformation_dbt` créé par l'Asset à 12:21:25, `construire` de 12:21:26 à 12:23:04, première tentative, `PASS=61 WARN=0 ERROR=0`, 0 ligne avec l'hôte.
- Bronze relu : 342 463 et 37 557, doublons 0, max `collecte_ts` 2026-11-27 09:45:01.417 ; curseurs au 2026-11-27 10:00 (relus à 13:24, mis à jour à 12:20:52 et 12:21:20).
- 11 comptes relus de 13:19 à 13:22 égaux aux attendus recalculés : `dim_station` 11 528 lignes et 9 858 stations ; `fct_ruptures` 42 083 événements et 8 951 stations ; `fct_prix` 342 463 lignes, 34 457 courantes, 9 746 stations, 0 non plausible ; `mart_prix_commune_jour` 14 jours (max 26/11), 287 954 lignes, 447 831 prix de station. Sans attendu : 22 078 ruptures en cours, 247 versions sans commune, 5 554 communes, 472 lignes sans niveau de vie.
- Mémoire d'airflow : maximum relevé 2,702 Gio à 12:22:48 (7 relevés de 12:20:36 à 12:23:13).

### Écarts du jour (détail dans `learnings.md`)
- Deux attendus faux dans la spec : L6 « 12 au 25/11 » (mesuré : 13 jours non consécutifs) ; L2 « proche de 201 » (mesuré : 0, `en_vigueur` exclut déjà les prix sans commune).
- Une consigne de reprise du 26/11 recollée le 27/11 : arrêt et question, rien exécuté.

### Tests et commits
- `make test-tout` : 485 + 73 + 5 = **563** (13:22:12 à 13:23:09, code retour 0).
- Commits du 27/11 : le commit de ce HANDOFF seulement.
- État du dépôt : `origin/main` à `cccb51b` au début de la séance ; push prévu juste après ce commit, à vérifier par `git ls-remote` à la reprise.

## 0p. Archive du 2026-11-26, J10 clos

Archive : le bloc 0 fait foi.

Spécification : `docs/journal/J10_spec.md` (section 9b). Debrief : `docs/journal/J10.md` (section 1b). Toutes les heures de ce fichier sont en UTC.

J10 est clos : `transformation_dbt` reconstruit la chaîne gold après chaque chargement du bronze, sans geste manuel. Prochaine séance : J11 (section 1).

### Reprise du 26/11
- 09:22 : `make reprise` OK ; identifiants égaux à la section 2 ; `origin/main` à `4da2b75` (`git ls-remote`) ; mémoire 2,255 Gio. Conteneurs redémarrés à 07:24 après le `make pause` du 25/11 (StartedAt ; l'identifiant ne change pas sur stop puis start).

### Sauvegardes avant recréation
- `pg_dump -Fc` dans `data/backups/` : `collecte_20261126T100628Z.dump` (13 485 288 octets, SHA-256 `b69e0886...95604354`) et `airflow_20261126T100628Z.dump` (247 173 octets, `b814b1b7...35c72f8c`) ; empreintes égales dans le conteneur et sur l'hôte ; `pg_restore --list` code 0 (9 et 45 lignes TABLE DATA).

### DAG et test (commit `6833dc5`)
- `airflow/dags/transformation_dbt.py` : `schedule=[Asset("carburant_bronze")]`, `catchup=False`, `max_active_runs=1`, créé en pause, une tâche `construire` (`retries=1`, `retry_delay` 10 min, `execution_timeout` 30 min) qui appelle `lancer_dbt(commande_dbt(), environnement_dbt(os.environ))`. `controler` de `chargement_bronze` porte `outlets=[Asset("carburant_bronze")]`.
- `ingestion/tests/test_structure_dags.py` (7 tests, dossier lu dans `DOSSIER_DAGS`) : rouge observé avant le DAG ; mutation `outlets` retiré dans une copie hors dépôt : seul `test_controler_emet_l_asset_bronze` rouge, empreinte de `airflow/dags` identique.
- Commit `613dd45` : règle « Fin de session » dans `CLAUDE.md`.

### Recréation d'airflow (11:01)
- `stop airflow`, port 8081 libre au premier essai, `up -d --no-deps airflow` sans `--build`. Avant : `f12be32bd7bc...` sur `sha256:3e865283...` ; après : `4f3988e13a11...` sur `sha256:5875415f...` ; postgres inchangé. dbt 1.12.6 et databricks 1.13.0 ; `/opt/airflow/dbt` en `ro` (`/proc/mounts`) ; aucune erreur d'import ; `unpause` de `transformation_dbt` à 11:02.

### Chaîne réelle de 12:20
- `chargement_bronze` de 12:20:00 à 12:21:29 (`controler` fini à 12:21:28) ; run `transformation_dbt` créé par l'Asset à 12:21:28, tâche de 12:21:29 à 12:23:09, première tentative, `PASS=61 WARN=0 ERROR=0`, aucune ligne d'hôte dans le log.
- Bronze relu : `prix_flux` 322 600, `station_etat_flux` 36 948 (égaux aux attendus recalculés avant 12:20), doublons 0, max `collecte_ts` 2026-11-26 09:45:01, curseurs au 2026-11-26 10:00.
- 11 comptes relus égaux aux attendus recalculés : `dim_station` 11 521 lignes et 9 857 stations ; `fct_ruptures` 41 735 événements et 8 944 stations ; `fct_prix` 322 600 lignes, 34 435 courantes, 9 743 stations, 0 non plausible ; `mart_prix_commune_jour` 13 jours, 266 915 lignes, 414 458 prix de station. Sans attendu : 22 065 ruptures en cours, 226 versions sans commune, 5 554 communes, 437 lignes sans niveau de vie.
- Mémoire d'airflow : maximum relevé 2,603 Gio pendant le build (relevés à partir de 12:22:00).

### Écarts du jour (détail dans `learnings.md`)
- 6 rouges attendus, observés 1 failed et 5 errors (fixture en `KeyError`) : arrêt, équivalence acceptée sur décision.
- 486 verts annoncés, 485 obtenus (le test d'import était déjà vert dans le run rouge) : attendu recalculé avant le lancement.
- `Get-Date -AsUTC` absent de Windows PowerShell 5.1 : heures par `date -u`.

### Tests et commits
- `make test-tout` : 485 + 73 + 5 = **563** (12:56:22, code retour 0).
- Commits du 26/11 : `6833dc5`, `613dd45`, plus le commit de ce HANDOFF.
- État du dépôt : `origin/main` à `4da2b75` au début de la séance ; push prévu juste après ce commit, à vérifier par `git ls-remote` à la reprise.

## 0q. Archive du 2026-11-25, J10 en cours

Archive : le bloc 0 fait foi. Spécification : `docs/journal/J10_spec.md` (section 9b). Debrief : `docs/journal/J10.md`. Toutes les heures de ce fichier sont en UTC.

### Reprise du 25/11
- 10:08 : identifiants des conteneurs égaux à la section 2 ; `HEAD` et `origin/main` égaux à `409ca63` (`git ls-remote`) ; mémoire d'airflow 2,374 Gio. Pas d'arrêt depuis le 24/11, donc aucun rejeu de `chargement_bronze` le matin.

### Build en chaîne manuel après le chargement de 12:20
- `chargement_bronze` du 25/11 12:20 en success (12:20:00 à 12:21:27). `make lire-bronze` (12:22) : `prix_flux` 306 050, `station_etat_flux` 36 296, max `collecte_ts` 2026-11-25 09:45:03, doublons 0.
- `dbt build --select dim_station fct_ruptures fct_prix mart_prix_commune_jour` de 12:24:01 à 12:25:40 : PASS 61, WARN 0, ERROR 0.
- 11 comptes relus égaux aux attendus recalculés : `dim_station` 11 513 lignes, 9 856 stations ; `fct_ruptures` 41 419 événements, 8 940 stations ; `fct_prix` 306 050 lignes, 34 413 courantes, 9 742 stations, 0 non plausible ; `mart_prix_commune_jour` 12 jours, 245 908 lignes, 381 173 prix de station. Sans attendu : 22 165 ruptures en cours, 201 versions sans commune, 5 550 communes, 402 lignes sans niveau de vie.

### J10 section 5 : `ingestion/taches_dbt.py` en TDD
- Commit `0660258` : `commande_dbt` (build des 4 modèles, aucune option de chemin), `environnement_dbt` (copie de l'environnement, `DBT_PROJECT_DIR` et `DBT_PROFILES_DIR` sur `/opt/airflow/dbt`, target et logs sous `/tmp/dbt`, statistiques coupées), `masquer` (hôte avec et sans `https://`, jeton, entrepôt), `lancer_dbt` (sans shell, sortie masquée, `ErreurDbt` avec le seul code).
- Commit `2d3d12c` : `DELAI_DBT_S = 25 * 60`, `timeout` transmis, `ErreurDbt` « dbt dépassé » `from None` sans sortie partielle.
- Rouge observé avant chaque module ; mutants M1 à M8 tués (détail dans `J10.md`) ; `make test` 478.

### Image et compose (commit `09635ed`), conteneur NON recréé
- Dockerfile : venv `/opt/dbt-venv` (requirements-dbt.txt, `PIP_USER=false`), après le `pip install` d'Airflow. Compose : `./dbt:/opt/airflow/dbt:ro`. Aucune variable `DBT_*` dans le compose (posées par `environnement_dbt`).
- `docker compose build airflow` de 14:28:56 à 14:29:54, code 0 : image `sha256:5875415f2e64...`, 3,91 GB contre 2,96 GB. Le conteneur en marche reste sur `sha256:3e865283013c...` (sans tag, gardée pour le retour arrière).
- Contrôles en conteneurs jetables : dbt-core 1.12.6, dbt-databricks 1.13.0 ; Airflow 3.0.6 ; `dbt/` en `Read-only file system` ; `dbt parse` et `dbt debug` par `lancer_dbt`, code 0, « All checks passed! », lignes d'hôte masquées ; rien d'écrit sous `dbt/`.
- Mémoire d'airflow 2,32 Gio (14:59).

### Écarts du jour (détail dans `learnings.md`)
- Attendu de 3 rouges faux dans la consigne (4 : le test b lisait une constante absente) ; arrêt, reprise sur accord.
- 6a lancé depuis Git Bash : chemin `/opt/...` converti par MSYS ; 6b et 6c lancés dans la même commande, après l'échec de 6a. Depuis : `MSYS_NO_PATHCONV=1`, dbt par `bash -c '...'`, une commande par appel.

### Tests et commits
- `make test-tout` : 478 + 73 + 5 = **556** (15:17:39, code retour 0).
- Commits du 25/11 : `0660258`, `2d3d12c`, `09635ed`, plus le commit de ce HANDOFF.
- État du dépôt : `origin/main` à `409ca63` au début de la séance ; push prévu juste après ce commit, à vérifier par `git ls-remote` à la reprise.

## 0r. Archive du 2026-11-24, J9

Archive : le bloc 0 fait foi.

Spécification : `docs/journal/J9_spec.md` (révisée le 24/11, section 9b : décisions après le STOP 0 ; version du 23/11 dans `J9_spec_v1_20261123.md`). Debrief : `docs/journal/J9.md`. Mesures : `docs/journal/J9_stop0/`. Guide : `docs/journal/guides/J9_guide.md`. Toutes les heures de ce fichier sont en UTC.

J9 est clos. Prochaine séance : section 1.

### Reprise du 24/11
- `origin/main` égal à `HEAD` (`052cbb1`) : push de J8 confirmé par `git ls-remote`. Identifiants des conteneurs égaux à la section 2. Pause du 23/11 16:15 au 24/11 07:50 (run de 16:30 rejoué, success). Mémoire d'airflow 2,186 Gio à 07:53.
- Entrepôt refusé (`BAD_REQUEST: Cannot create the resource, please try again later.`) : mesures de CC, `make lire-bronze` et `source freshness` de 07:53:22 à 07:55:04 (4 essais) ; sondes de l'utilisateur (`make bootstrap-controles` lancé par l'utilisateur, heures relevées en heure de Paris et converties) : KO vers 08:21, OK vers 09:18 ; première requête acceptée mesurée par CC à 09:58:41. Cause : inconnue.
- `chargement_bronze` du 24/11 12:20 en success (12:20:00 à 12:21:23), curseurs au 2026-11-24 10:00.

### STOP 0 et décisions (9b de la spec)
- M1 : 6 codes de carburant identiques dans les prix et les ruptures. M3 : 272 527 lignes, 9 737 stations, `maj_apres_collecte` 0. M5 : `midi_utc` 10:00 le 23/10, 11:00 à partir du 29/10 ; écart de 15 minutes autour de midi les jours de collecte continue. M2 : 0 prix hors [0,5 ; 3,5].
- F3 bornes 0,5 et 3,5 incluses ; F5 écart autour de midi au plus 30 minutes ; F8 âge maximal 90 jours ; F9 prix en rupture à midi exclus ; ajout de `premiere_observation_ts` dans `fct_prix`.

### Réalisé
- Commit `d3753f5` : bornes de prix plausibles en variables (`prix_plausible_min`, `prix_plausible_max`) ; SQL compilé du test identique à l'octet ; mutation borne à 2,0 : WARN 104 776.
- Commit `c5d1201` : `fct_prix` public sous contract, 6 unit tests, test singulier « une version courante au plus », `mutually_exclusive_ranges` par (station, carburant) ; MP1 à MP3 rouges sur le seul test visé (MP3 après correction des données de test).
- Commit `fa5d1cf` : `ecart_midi_max_minutes` et `prix_age_max_jours` ; `mart_prix_commune_jour` public sous contract, 7 unit tests ; MM1b, MM2 à MM5 rouges sur le seul test visé ; MM1 (midi en UTC) donne `1.8000→1.9000` au 24/10 et rougit aussi les 6 autres tests (section 7).
- Parent figé : `fct_prix` reconstruit seul après le chargement de 12:20, `relationships` vers `dim_station` en FAIL 4 (station 62112001, première observation 24/11 09:30:01). Corrigé par le build en chaîne (section 1) : PASS 45, puis mart PASS 16.
- Comptes relus égaux aux attendus recalculés (12:46 à 12:49) : `dim_station` 11 506 (9 856 courantes) ; `fct_ruptures` 41 095 événements (22 416 en cours) ; `fct_prix` 288 988 (34 380 courantes, 9 739 stations, 0 non plausible, 194 sans commune) ; `mart_prix_commune_jour` 224 961 lignes, 11 jours, 348 120 prix de station, 5 550 communes, 367 sans niveau de vie.
- Fin de séance : `make lire-bronze` (14:01:08) `prix_flux` 288 988, `station_etat_flux` 35 461, max `collecte_ts` 2026-11-24 09:45:01, doublons 0 ; freshness 3 PASS à 14:01:39 (âge déduit de `max(collecte_ts)` : environ 4 h 16).

### Tests et commits
- `make test-tout` : 462 + 73 + 5 = **540** (13:28:06 puis 14:48:14 en clôture, code retour 0 les deux fois). Les unit tests et tests de données dbt tournent sur Databricks, hors de ce total.
- Commits du 24/11 : `d3753f5`, `c5d1201`, `fa5d1cf`, plus le commit de ce HANDOFF.
- État du dépôt : `origin/main` à `052cbb1` au début de la séance ; push des commits de J9 fait à 15:18:50, `git ls-remote` égal à `d6709ff`.

### J10 commencé le 24/11 (STOP 0 fait, rien de déployé)
Spécification : `docs/journal/J10_spec.md` (section 9b). Mesures : `docs/journal/J10_stop0/` (K0 à K2 à 15:56 ; K3 et parse à 16:05 ; K4 et K5 de 16:17 à 16:25). Image, compose et DAG inchangés.
- G1 retenue, venv dédié dans l'image : K3, `requirements-dbt.txt` installé en 40 s sur Python 3.12.11, aucun conflit ; dbt-core 1.12.6, dbt-databricks 1.13.0, dbt-spark 1.10.3 ; `PIP_USER=false` nécessaire.
- G2 retenue, Asset `carburant_bronze` : K2, `airflow.sdk.Asset` disponible en 3.0.6.
- G3 retenue, `dbt build --select dim_station fct_ruptures fct_prix mart_prix_commune_jour` : K5, 1 min 41 s (16:20:16 à 16:21:57), PASS 61, ERROR 0, 11 comptes relus égaux aux attendus ; `+mart_prix_commune_jour` non mesuré.
- G4 retenue, forme précisée : `dbt/` monté en lecture seule sur `/opt/airflow/dbt` ; chemins par variables d'environnement (`DBT_PROJECT_DIR`, `DBT_PROFILES_DIR` sur `/opt/airflow/dbt`, `DBT_TARGET_PATH`, `DBT_LOG_PATH` sous `/tmp`, `DBT_SEND_ANONYMOUS_USAGE_STATS=false`) ; parse, debug et build sans rien écrire dans `dbt/` (`git status` identique).
- G5 confirmée : `dbt debug` « All checks passed! » avec l'environnement existant du conteneur, aucun nouveau secret.
- G7 tenue : maximum cumulé 2,897 Gio (airflow 2,328, jetable 0,569), sous 3,5 Gio.
- G6 et G8 inchangées.
- Ordre de déploiement : `airflow/dags/` est monté en direct ; DAG `transformation_dbt` et `outlets` de `chargement_bronze` écrits seulement avec le Dockerfile et le compose, dans la séance de la recréation, avant 12:20.
- État du dépôt : `origin/main` à `d6709ff` ; push prévu juste après ce commit, à vérifier par `git ls-remote` à la reprise.

## 0s. Archive du 2026-11-23, J8

Archive : le bloc 0 fait foi. Spécifications : `docs/journal/J7_spec.md` (section 12b : D, E, C) et `docs/journal/J8_spec.md` (section 9b). Debrief : `docs/journal/J8.md`. Mesures du STOP 0 de J8 : `docs/journal/J8_stop0/`. Guide : `docs/journal/guides/J8_guide.md`. Toutes les heures de ce fichier sont en UTC.

J7 et J8 sont clos.

### Reprise du 23/11
- `chargement_bronze` des 20, 21 et 22/11 en success (celui du 22/11 rejoué le 23/11 de 07:52 à 07:54), puis run du 23/11 12:20 en success (12:20:00 à 12:20:48). `warehouses.start` accepté par `make lire-bronze` à 09:40 ; aucun refus depuis le 19/11.

### J7 terminé
- Section D (commit `29adcfd`) : `ErreurBootstrap("démarrage de l'entrepôt impossible (<classe>, <error_code ou inconnu>)")`, jamais le message du SDK, `from None` gardé, `error_code` filtré sur `[A-Z][A-Z0-9_]{0,63}`. 4 tests ; MD1 et MD2 rouges. Le diagnostic est visible dans le log d'Airflow, pas dans `make charger-bronze` (section 7).
- Section E (commit `1aef54c`) : skill `dbt-conventions`, exception SCD2 depuis un journal de versions.
- Section C (commit `0e84217`) : `dim_station` en îlots, 5 unit tests, 6 tests de données (test singulier avec `group='carburants'` pour lire le staging `private`) ; MS1 à MS3 rouges. M4 du 23/11 12:36 : 11 498 lignes, 9 855 stations ; table relue égale.

### J8
- STOP 0 : 40 596 événements de rupture, 8 936 stations, 0 changement de type. `debut` étiqueté `+00:00` mais en heure de Paris : 5 268 débuts après leur première observation lus en UTC, 0 lus en heure de Paris (J8-M4c). Passage à l'heure d'hiver 2026 : **25/10 01:00 UTC** (pas le 26/10). Heures ambiguës ou inexistantes dans les données : 0.
- Section 5 (commit `cd6933d`) : 12 colonnes de rupture typées dans le staging ; unit test de fuseau à 4 lignes ; filet D3b (0.17, 0.28, 0.07, 0.37, 0.38, 0.23) et `accepted_values` (`definitive`, `temporaire`).
- Section 6 (commit `f0df100`) : `int_ruptures__observations` (vue, 105 222 lignes) et `fct_ruptures` (table, 40 596 événements, 22 789 en cours, 95 sans commune) ; 5 unit tests ; tests singuliers `rupture_debut_ts <= premiere_observation_ts` et `fin_observee_ts >= premiere_observation_ts` (error), un type par événement (warn) ; MR1 et MR2 rouges.
- Section 7 (commit `38a7dd8`) : les trois marts en `public`, contract appliqué, `not_null` sur 9 clés (`is_nullable` NO relu) ; MK (`station_id` déclaré `string`) arrêté à la compilation. `marts/` reste `protected` par défaut dans `dbt_project.yml` : chaque mart se déclare `public`.
- Section 8 (commit `8d86f3f`) : garde, `marts/` implique `public` et contract, `public` implique `marts/` ; G1 et G2 rouges.

### Tests et commits
- `make test-tout` (15:58:57 UTC, code retour 0) : 462 + 73 + 5 = **540**.
- Commits du 23/11 : `29adcfd`, `1aef54c`, `0e84217`, `cd6933d`, `f0df100`, `38a7dd8`, `8d86f3f`, plus le commit de ce HANDOFF.
- État du dépôt : `origin/main` à `6abe30b` au début de la séance ; push prévu juste après ce commit, à vérifier par `git ls-remote` à la reprise.

## 0t. Archive du 2026-11-19, J7 partiel

Archive : le bloc 0 fait foi.

Spécification : `docs/journal/J7_spec.md` (D3b et méthode de mutation tranchées en section 8). Debrief : `docs/journal/J7.md`. Mesures du STOP 0 : `docs/journal/J7_stop0/`. Toutes les heures de ce fichier sont en UTC.

### Prochaine séance (faite le 23/11, voir bloc 0s), dans l'ordre
1. Correction de l'`error_code` dans `assurer_entrepot` (`ingestion/adaptateurs_databricks.py`) : garder le type de l'exception et son `error_code` dans `ErreurBootstrap`, jamais le message ; TDD ; écriture dans `ingestion/` en fenêtre :01 à :14, hors run en cours.
2. Section C de `docs/journal/J7_spec.md` : `dim_station` (attendu de lignes recalculé par M4 juste avant le build ; 11 479 au 19/11 16:06).

### Reprise du 19/11
- Conteneurs démarrés à 08:19:25 (airflow) et 08:19:20 (postgres), identifiants égaux à la section 2 (lus à 10:19). `origin/main` égal à `HEAD` (`c2c2b8e`) : push de J6 confirmé.
- Premier run de `collecte_flux` (`scheduled__2026-11-17T14:45`, 08:19:34 à 08:19:53) en success : 1 034 stations changées sur 9 852 connues, **10,50 %**, garde-fou des 30 % non déclenché (après environ 42 h d'arrêt) ; 1 036 versions (2 stations nouvelles).
- `chargement_bronze` : rejeu `scheduled__2026-11-18T12:20` (tentatives à 08:19:50 et 08:24:54) et run du 19/11 12:20 (12:25:06) en `failed`, `controler` en `upstream_failed` ; `ErreurBootstrap: démarrage de l'entrepôt impossible` (`warehouses.start` refusé, entrepôt lu `STOPPED`). `start` de diagnostic accepté à 15:32:11, `RUNNING` à 15:32:20. Cause des refus : inconnue (section 7).
- `make dbt ARGS="parse"` ne démarre pas l'entrepôt (`STOPPED` à 14:11:47 et à 14:15:01, parse à 14:14:34).

### Rattrapage du bronze (manuel, `--max-appels 1`)
- `make charger-bronze ARGS="--table prix_flux --max-fenetres 48 --max-appels 1"` (16:02:39, 63 s) puis `--table station_etat_flux` (16:04:10, 52 s) : 48 fenêtres chacune [17/11 10:00, 19/11 10:00[, 41 vides, 7 fichiers.
- Totaux relus à 16:05:12 : `prix_flux` **233 649**, `station_etat_flux` **31 799** (attendus : 212 301 + 21 348 et 30 154 + 1 645), doublons 0, max `collecte_ts` 2026-11-19 09:45:01 ; curseurs `export_curseur` au 2026-11-19 10:00.
- Freshness à 16:05:27 : 3 PASS (`prix_flux` et `station_etat_flux` 6,34 h, `ref_station_commune` 88,09 h).
- Avant le rattrapage, le dernier `collecte_ts` du bronze était 2026-11-17 09:45:02 (et non « vers 10:45 » comme écrit le 17/11).
- Mémoire d'airflow : 2,263 Gio (15:40), 2,35 Gio (16:02 et 16:03), 2,264 Gio (16:07) ; 140 PIDS.

### Section A (commit `1cb0bb8`)
- Entrée `unit_test` retirée de `TYPES_GARDES`. M5 avant le retrait : 0 nœud `unit_test` dans `manifest["nodes"]`, 13 sous `manifest["unit_tests"]` ; macros `test_not_null_proportion` et `test_mutually_exclusive_ranges` présentes (dbt_utils 1.4.1). Garde 4 passed à 16:34 et 17:31.

### STOP 0 (détail dans `docs/journal/J7.md`)
- M0 : 18 colonnes extraites par `get_json_object`. M1 : 31 799 lignes, taux de 54,1181 % à 100 %. M2 : 33 clés, toutes présentes sur toutes les lignes ; compte M1 égal aux valeurs non nulles de M2 pour les 18 colonnes. M3 : `services_json` tableau JSON de chaînes (D6 confirmée). M4 : 9 854 stations, `dim_station` attendue à 11 479 lignes ; 2 533 versions dues au seul ordre de `services`.
- 12 clés de rupture pour J8 : `e10`, `e85`, `gazole`, `gplc`, `sp95`, `sp98`, chacune `_rupture_debut` et `_rupture_type`.

### Section B (commit `aba7a07`)
- 18 tests `dbt_utils.not_null_proportion` en error sur `stg_carburants__station_etats` : D3 (taux moins 1 point, au millième inférieur) 0.99 ou 0.988 sur 11 colonnes ; D3b (moitié du taux, au centième inférieur) sur `horaires_json` 0.43, `services_json` 0.46, `ruptures_json` 0.48, `carburants_disponibles_json` 0.45, `carburants_indisponibles_json` 0.45, `carburants_rupture_definitive_liste` 0.39, `carburants_rupture_temporaire_liste` 0.27. Description de `code_departement` réécrite (34 lignes au 19/11).
- `make dbt ARGS="build --select stg_carburants__station_etats"` (16:30:43 à 16:31:35) : PASS 32, WARN 1 (`not_null_stg_carburants__station_etats_code_departement`, 34 lignes), ERROR 0 ; 29 tests de données (11 avant), 3 unit tests.
- Mutations sans écriture (montage du SQL compilé du test sur le modèle muté, `dbt show`) : témoin 0 ligne (latitude et ville), MN1 `$.latitud` et MN2 `$.vile` 1 ligne chacune, `not_null_proportion` 0.0 ; empreinte du modèle réel identique avant et après.

### Tests et commits
- `make test-tout` (17:31:07 UTC, code retour 0) : 458 + 73 + 4 = **535** (aucun test pytest ajouté).
- Commits du 19/11 : `1cb0bb8` test(dbt) retrait de l'entrée unit_test de la garde, `aba7a07` test(dbt) filet de taux de non-NULL, plus le commit de ce HANDOFF.
- État du dépôt : `origin/main` à `c2c2b8e` au début de la séance ; push prévu juste après ce commit, à vérifier par `git ls-remote` à la reprise.

## 0u. Archive du 2026-11-17, J6

Archive : le bloc 0 fait foi.

Spécification : `docs/journal/J6_spec.md` (section 12 : écarts 5 à 9 validés). Debrief : `docs/journal/J6.md`. Mesures du STOP 0 : `docs/journal/J6_stop0/`. Toutes les heures de ce fichier sont en UTC.

### Reprise du jeudi 19/11 : faite, voir bloc 0t

### Référentiels au bronze
- Rattachement station commune : `com_arm_code` du flux quotidien (option D, décision du 17/11). `make charger-station-commune` (10:02 UTC) : fichier de 6 492 958 octets, `fichier_date` 2026-11-16, table Postgres `ref_station_commune` à 9 952 lignes dont 9 941 avec code, validée par GX (minimum 9 500, format du code, station unique) et remplacée en une transaction.
- `make charger-referentiels-bronze ARGS="--table toutes"` (lancé à 10:47:12 UTC, 44 s) : 5 tables dans `carburant_bronze`, comptes égaux à Postgres relus avant (`ref_cog_commune` 37 496, `ref_cog_departement` 101, `ref_cog_region` 18, `ref_filosofi_commune` 34 813, `ref_station_commune` 9 952). Une table est remplacée en entier : un Parquet par table et par chargement dans `/Volumes/workspace/carburant_bronze/depot/referentiels/<table>/`, puis `CREATE OR REPLACE TABLE ... AS SELECT * FROM read_files(...)`, puis comptage. Garde : seulement `workspace.carburant_bronze.<table de la liste>` et le dossier `referentiels/` du Volume.
- `read_files` ajoute **`_rescued_data`** (string) : gardée (écart 8), 0 valeur non nulle sur les 5 tables ; test `expression_is_true "_rescued_data is null"` en error sur chaque source. Schéma en section 4.
- Mémoire d'airflow pendant les chargements : 2,35 à 2,45 Gio.

### dbt (J6)
- Sources : `insee` (schéma `carburant_bronze`, 4 tables COG et Filosofi, `freshness: null`) ; `ref_station_commune` ajoutée à `carburant_bronze`, freshness sur `cast(fichier_date as timestamp)`, warn 45 jours, error 90 jours (écart 7 : un vieux fichier rechargé ne paraît pas frais).
- Variables : `cog_millesime: 2026`, `filosofi_millesime: 2023`.
- Staging (vues privées, `carburant_silver`) : `stg_insee__cog_communes` (clé `commune_cle` sur millesime, typecom, com ; 37 496), `stg_insee__cog_departements` (101), `stg_insee__cog_regions` (18), `stg_insee__filosofi_communes` (clé `filosofi_cle` sur geo_object, codgeo ; 34 813), `stg_carburants__station_communes` (9 952). `charge_ts` est l'heure du bronze partout (même sens que `stg_carburants__prix`), `postgres_charge_ts` l'heure de la base de collecte.
- `carburant_gold.dim_commune` (table, `protected`, sans contract jusqu'à J8) : une ligne par COM ou ARM, **34 920** (34 875 COM et 45 ARM, attendu recalculé sur le staging) ; parent : `comparent` pour un ARM, le code lui-même pour un COM ; Filosofi joint sur (`geo_object = commune_type`, `codgeo = commune_code`), même géographie que le COG 2026 (fiche filosofi, ligne 11) ; taux de `niveau_vie_median_eur` renseigné 88,31 %, test singulier en warn sous 87,31 %.
- `carburant_silver.int_stations__commune` (vue, `protected`) : une ligne par station de `stg_carburants__station_etats` (9 851). Code COM ou ARM tel quel, sinon parent d'un COMD ou d'un COMA (écart 6) ; lit `stg_insee__cog_communes` (écart 9) ; `departement_code_flux` du dernier état, `departement_code_cog` du COG ; `rattachement_source` = `flux_quotidien` si un code est trouvé.
- **Couverture : 9 829 sur 9 851, 99,777 %**, égale au STOP 0 (18 stations absentes du quotidien, 4 sans code, 0 code hors COG) ; **seuil 99,27 %**, test singulier en error. 0 écart de département (test en warn). 9 817 stations couvertes ont un niveau de vie médian.
- Build `+dim_commune +int_stations__commune` (13:35:42 à 13:37:20 UTC) : PASS 91, WARN 1, ERROR 0. Le warn : `not_null_stg_carburants__station_etats_code_departement`, 31 lignes pour 4 stations (24 lignes au J5).
- Garde des schémas : 4 tests ; nouveau test par dossier (`marts/` dans `carburant_gold`, `intermediate/` dans `carburant_silver`), sondes sans config sous `marts/` et `intermediate/`.
- Mutations (copies hors dépôt, restauration prouvée par empreinte) : filtre de millésime, MT, MP, MD, MC, MG tuées ; **MI** (`and direct.commune_code is null` retiré) survit : mutant équivalent (le `coalesce` préfère déjà le COM, aucun code à plusieurs lignes COMD ou COMA dans le COG 2026), code inchangé (décision du 17/11).
- **Le connecteur SQL de dbt démarre l'entrepôt de lui-même** : `STOPPED` à 08:06:57 UTC, `RUNNING` à 08:07:45 après `dbt source freshness` (une seule observation). Contraire à `execute_statement` du 13/11, refusé sur un entrepôt arrêté (bloc 0x).

### Heures des rapports
- Les heures du matin du 17/11 étaient déjà en UTC (preuves : freshness `2026-11-17T08:07:34+00:00` ; Parquet `ref_cog_region__20261117T100326Z` écrit entre 10:03:16 et 10:03:41). Seul le premier rapport de l'après-midi était en heure locale (13:25 à 13:28 au lieu de 12:25 à 12:28 UTC) ; la correction qui avait converti 10:47 en 09:47 était fausse. Voir `learnings.md`.

### Tests et commits
- `make test-tout` (14:31:54 UTC, code retour 0) : conteneur 458, hôte 73, garde dbt 4, soit **535** (attendu recalculé : 534 plus le nouveau test de garde).
- Commits du 17/11 : `77b7009` docs (règles d'accord groupé), `6f4cdb9` feat(ingestion) rattachement station commune, `472fe45` feat(ingestion) référentiels vers le bronze, `28dec48` build cibles make, `11df76a` feat(dbt) sources et staging Insee, `8518325` feat(dbt) staging du rattachement, `03e5825` feat(dbt) dim_commune, `0739187` feat(dbt) rattachement des stations, `a65211e` test(dbt) garde intermediate et marts, `65cdc14` docs(fiches) flux quotidien et com_arm_code, plus le commit de ce HANDOFF.
- État du dépôt : `origin/main` à `2f3f4da` au début de la séance ; push prévu juste après ce commit, à vérifier par `git ls-remote` à la reprise.

## 0v. Archive du 2026-11-16, ancien J5 dbt
Archive : le bloc 0 fait foi. Correction du 17/11 : les commits listés ci-dessous comme « non poussés à l'écriture » ont été poussés ensuite, `origin/main` à `2f3f4da` (`git ls-remote` du 17/11 à la reprise).

Spécification : `docs/journal/J5_spec_dbt.md` (section 9 : écarts validés au STOP D). Debrief : `docs/journal/J5_dbt.md`.

### Reprise de session (dans cet ordre)
1. `make reprise`, puis comparer les identifiants des conteneurs avec la section 2 (inchangés le 16/11 à 15:36 : airflow `f12be32bd7bc...`, postgres `9b3b0a0f...`).
2. `git status -sb`, `git log origin/main..HEAD --oneline`, `git ls-remote origin refs/heads/main` : relever l'état réel avant toute consigne qui cite des étapes déjà faites.
3. **Avant le premier dbt de la séance** : relever l'état de l'entrepôt en lecture seule (SDK, `warehouses.get`, champ `state` uniquement, jamais l'identifiant) ; sert à trancher si le connecteur SQL de dbt démarre l'entrepôt seul (7 s au `dbt debug` du 16/11, cause non établie).
4. Ne jamais lire `.env`, ne jamais afficher `DATABRICKS_*` ni l'identifiant d'entrepôt.

### Projet dbt (`dbt/`, projet `observatoire_carburant`)
- dbt Core **1.12.6** (contrainte `dbt-core<1.12.7` de dbt-databricks **1.13.0**), dans `.venv-dbt` (Python 3.12.10, `requirements-dbt.txt`, 84 paquets). dbt_utils 1.4.1 (`packages.yml`, `package-lock.yml`). `dbt --version` annonce dbt v2 : on reste en 1.12.6 (spec), pas de 1.12.7 ni de v2.
- Profil `dbt/profiles.yml` versionné, uniquement des `env_var` ; `make dbt` inclut `.env` pour cette seule cible et pose `DBT_PROFILES_DIR` et `DBT_PROJECT_DIR` sur `dbt/`. Cible `dev`, catalogue `workspace`, `threads: 2`.
- Macro `generate_schema_name` : schéma personnalisé tel quel. Staging en vue dans `carburant_silver`, `+group: carburants` sur tout le projet, `+access: private` sur staging. Tests rattachés à `carburant_silver` (`data_tests: +schema`).
- Sources `carburant_bronze.prix_flux` et `station_etat_flux` : freshness sous `config` sur `collecte_ts`, **warn 28 h, error 52 h** (calcul : marge de 2 h de `ingestion/fenetres.py`, donc `max(collecte_ts)` vers J 09:45 après le run de 12:20 ; âge maximal normal 26 h 36, 27 h 01 avec timeout et retry ; deux chargements manqués 51 h 01). Un error le lundi après un arrêt du week-end est attendu. `dbt source freshness` en pass le 16/11 à 15:03 (âge 4,31 h).
- **Deux vues dans `workspace.carburant_silver`** (seules relations du schéma, `information_schema` du 16/11) : `stg_carburants__prix` (197 932 lignes, clés distinctes 197 932) et `stg_carburants__station_etats` (28 260 lignes, clés distinctes 28 260), égales au bronze relu.
- `dbt build --select staging` : PASS=38, WARN=1 (24 lignes sans `code_departement`), ERROR=0, TOTAL=39. Unit tests : maj sans conversion de fuseau (ligne du 29/03, passage à l'heure d'été), coordonnées divisées par 100 000 (entière, décimale, non numérique), `automate_24_24` en comparaison exacte, clé absente à NULL. Mutations G1 (division par 10 000) et G2 (`from_utc_timestamp`) vues rouges.
- Garde des schémas `make test-dbt-garde` (`dbt/garde/test_garde_schemas.py`, 3 tests) : `dbt parse` dans pytest avec variables factices (`.env` jamais lu), manifest temporaire ; schémas `carburant_*` pour tous les nœuds et sources, staging privé, sonde de schémas exacts. Incluse dans `make test-tout`. Elle a trouvé la fuite `dbt_test__audit` (voir `learnings.md`).
- **`dbt/logs/` et `dbt/target/` ne sont jamais affichés en brut ni collés** : `dbt.log` contient l'hôte et le `http_path` en clair. Recherche ciblée seulement, avec l'hôte, `http_path` et l'identifiant d'entrepôt masqués.
- `dbt show --inline` passé par make : écrire `$$.` dans les chemins JSON, requête dans un fichier (heredoc à délimiteur entre guillemets) ; pas de `limit` dans la requête.
- Le flux instantané ne contient **aucun code INSEE** (voir section 3).

### À faire ensuite
1. Push des commits de la séance après accord (contrôles de la section 1).
2. J6 : code commune des stations (aucun code INSEE dans le flux instantané) : jointure spatiale (lat/lon et contours), `cp` plus `ville` vers le COG (ambigu), `com_arm_code` du flux quotidien ; à trancher en J6. Référentiels COG et Filosofi.
3. J7 : filet de taux de NULL sur les colonnes extraites du JSON (`get_json_object` renvoie NULL sans erreur sur une clé mal écrite) ; 12 colonnes de rupture typées ; snapshot `dim_station`.
4. Garde : l'entrée `unit_test` de `TYPES_GARDES` est inerte (les unit tests sont sous `manifest["unit_tests"]`, et ne créent qu'une vue temporaire de session) : à retirer ou à documenter.
5. Points ouverts hors J5 : voir le bloc 0w.

### Tests et commits
- `make test-tout` (15:35 UTC, code retour 0) : conteneur 400, hôte 73, garde dbt 3, soit **476** passés.
- `origin/main` à `9febba3` (`git ls-remote`, 15:36 UTC). Commits locaux de la séance, non poussés à l'écriture : `6e87cee`, `abf7ce1`, `50a3729`, `545618a`, `3763a66`, `465a9e1`, `2089c2d`, plus le commit de ce HANDOFF.

## 0w. Archive du 2026-11-16, fin du 3e jour de J5
Archive : le bloc 0 fait foi.

### Reprise de session (dans cet ordre)
1. `make reprise`, puis comparer les identifiants des conteneurs avec ceux de la section 2 (airflow `f12be32bd7bc...`, postgres `9b3b0a0f...`). Après un arrêt, le dernier déclenchement manqué de chaque DAG est rejoué une fois (voir ci-dessous) ; si `charger` de la collecte échoue avec le garde-fou des 30 %, voir `learnings.md` (12/11).
2. `git status -sb` et `git log origin/main..HEAD --oneline` : relever l'état réel avant toute consigne qui cite des étapes déjà faites.
3. Ne jamais lire `.env`, ne jamais afficher `DATABRICKS_*` ni un mot de passe.

### Chargement vers le bronze (Databricks)
- DAG `chargement_bronze` **actif** : `20 12 * * *` UTC, `catchup=False`, `max_active_runs=1`, retries 1 (5 min), timeout 20 min. Deux tâches : `charger` (`assurer_entrepot`, puis `charger_bronze.main`, toutes les tables, 48 fenêtres, 3 appels ; échec si un statut n'est ni `ok` ni `rien_a_faire`) puis `controler` (lecture `lire_bronze` des deux tables, échec sans retry si doublons > 0). Logique dans `ingestion/taches_bronze.py`.
- `catchup=False` avec `CronTriggerTimetable` : le dernier déclenchement passé est lancé une fois à la reprise ou à l'activation (observé le 16/11 : collecte 12:45 et 13:00 rejoués, `chargement_bronze` de 12:20 lancé à 13:06). Rejeux sans effet (idempotence).
- Premier run (déclenchement de 12:20, lancé à 13:06:58) : `success`, charger 30,9 s (entrepôt prêt en 11,1 s), controler 4,7 s ; une fenêtre par table ; curseurs des deux tables au **2026-11-16 11:00 UTC**.
- Totaux Databricks (lus à 13:08 par `make lire-bronze`) : `prix_flux` **197 932**, `station_etat_flux` **28 260**, doublons **0** (attendus recalculés : 196 832 + 1 100 et 28 060 + 200).
- Rattrapage manuel du 16/11 avant le DAG : `station_etat_flux` du 29/10 13:00 au 16/11 10:00 (9 appels, 431 s), `prix_flux` du 13/11 12:00 au 16/11 10:00 (2 appels, 76 s) ; contrôle global T0 moins D0 plus P vérifié (D0 = 168 lignes du 09/11 10:00 déjà chargées).
- `make lire-bronze` : lecture seule (total, min, max, doublons de clé, lignes d'une plage `[debut, fin[`), démarre l'entrepôt si besoin, aucune écriture.

### Incident du 16/11 07:21 (clos)
- Deux runs de `collecte_flux` (scheduled__2026-11-15T12:30 et scheduled__2026-11-16T07:15) en échec sur `valider` : flux reçu à 2 859 stations, sous `LIGNES_MIN = 5 000` des états ; `charger` en `upstream_failed` ; run de 07:30 normal. Cause dans la source : inconnue (réponse HTTP non conservée). Le contrôle a joué son rôle.

### Bascule d'airflow (16/11)
- Métadonnées d'Airflow sur la base Postgres `airflow` (neuve : ancienne base sauvegardée, puis `DROP` et `CREATE`). `databricks-sdk==0.156.0` dans l'image (`airflow/requirements.txt`). Interface sur `127.0.0.1:8081`.
- Les quatre `DATABRICKS_*` sont passées par nom dans `environment:` du compose (`NOM: ${NOM}`, valeurs lues dans `.env` par compose) : **révise la décision `AIRFLOW_CONN_DATABRICKS`**. Le jeton est visible par `docker inspect` et dans l'environnement des tâches.
- Mot de passe de l'interface régénéré à chaque recréation : `/opt/airflow/simple_auth_manager_passwords.json.generated` dans le conteneur, à lire soi-même.
- Procédure de recréation en trois temps : `docker compose stop airflow`, attendre que le port 8081 soit libre (`Get-NetTCPConnection -LocalPort 8081`), `docker compose up -d --no-deps airflow` ; si `ports are not available` : attendre 30 s puis `docker compose start airflow` (sans recréer). Premier essai du 16/11 en échec sur le port (cause inconnue), retour arrière, second essai réussi.
- Après une recréation : `collecte_flux` et `chargement_bronze` sont créés en pause (`dags_are_paused_at_creation=True`) : `airflow dags unpause` pour chacun.
- Sauvegardes prises juste avant : `data/backups/airflow_20261116T124713Z.dump` (112 103 octets) et `data/backups/collecte_20261116T124713Z.dump` (10 138 178 octets), lisibles par `pg_restore --list`.
- `make test` utilise une base de métadonnées sqlite dédiée (`/tmp/airflow_tests.db` du conteneur) : comptes de la base `airflow` identiques avant et après les tests.

### Périmètre
- Retirés du périmètre le 16/11 : B-lite (SIRENE), petits changements de `charger_bronze` (noms de fichiers, durée de l'entrepôt). Objectif 3 retiré.
- Retard d'environ 3 jours : le tampon J16-J17 est absorbé.

### À faire ensuite
1. Ancien J5 : `dbt init`, sources avec freshness, staging carburants (spécification donnée par le chat, ne pas deviner).
   - J6 : code commune des stations à obtenir (le flux instantané n'a aucun code INSEE, voir section 3) : jointure spatiale, `cp` plus `ville` vers le COG (ambigu) ou `com_arm_code` du flux quotidien, à trancher en J6.
2. Points ouverts hors J5 :
   - journaliser `observed_value` dans `valider` (aujourd'hui seul le type d'expectation est journalisé) ;
   - minimum GX de 5 000 lignes d'états (environ 51 % du volume), faible priorité : une station absente du flux n'est jamais écrite ;
   - brancher la purge (`data/lots` grossit) ;
   - refonte du garde-fou des 30 % (comparaison au lot précédent) ;
   - Makefile : `test_lire_bronze.py` et les tests Databricks (`test_chargement_databricks.py`, `test_adaptateurs_databricks.py`, `test_charger_bronze.py`, `test_taches_bronze.py`) aussi sur l'hôte ;
   - `passage_flux.etats_changes` exclut les stations nouvelles (définition à connaître : l'écart de 1 à 07:30 le 16/11 est une station nouvelle).
3. Clôture de séance : debrief-jour, `make test-tout`, HANDOFF, push après accord.

### Tests et commits
- `make test-tout` (13:31 UTC, code retour 0) : conteneur 400 passés, hôte 73 passés.
- `origin/main` à `b4f1a1a` à l'écriture (13:31 UTC) ; ces commits et celui du HANDOFF ont été poussés ensuite : `origin/main` à `9febba3` (`git ls-remote` du 16/11 à 13:57 UTC, aucun commit en avance).

## 0x. Archive du 2026-11-13, fin du 2e jour de J5
Archive : le bloc 0 fait foi. Lignes périmées (curseurs, totaux, à faire).

### Reprise de session (dans cet ordre)
1. `make reprise`, puis comparer les identifiants des conteneurs avec ceux de la section 2 (airflow `6bc98c61...`, postgres `9b3b0a0f...`). Après un arrêt, un rattrapage est attendu ; si `charger` échoue avec le garde-fou des 30 %, voir `learnings.md` (2026-11-12, garde-fou des états bloqué après 69 h d'arrêt).
2. `git status -sb` et `git log origin/main..HEAD --oneline` : relever l'état réel avant toute consigne qui cite des étapes déjà faites.
3. Reprendre le rattrapage de `station_etat_flux` (ci-dessous), puis les petits changements de `charger_bronze`, puis le DAG.
4. Ne jamais lire `.env`, ne jamais afficher `DATABRICKS_*`.

### État du chargement vers Databricks (carburant_bronze)
- Chaîne prouvée en réel : export Parquet par fenêtre, envoi dans le Volume, `COPY INTO` avec liste exacte de fichiers, comptage de contrôle, curseur dans la table `export_curseur` (base `collecte`).
- `prix_flux` : rattrapage terminé jusqu'au 13/11 12:00 UTC (dernière fenêtre close), 173 874 lignes des deux côtés, 42 fichiers distincts. La fenêtre du 09/11 de 10:00 à 11:00, chargée à la main le 13/11, est rejouée sans doublon.
- `station_etat_flux` : curseur au 29/10 13:00 UTC, plage égale à Postgres (10 003 lignes), total Databricks 10 171 (les 168 lignes de la fenêtre du 09/11 sont au-delà du curseur). Reste environ 35 fenêtres non vides et 15 400 lignes (mesure du 13/11 à 15:25, à recalculer par `COUNT` Postgres) : lots 4 (9 fenêtres), 7, 8, 9 et 11.
- Curseurs actuels dans `export_curseur` : prix_flux au 2026-11-13 12:00 UTC (mis à jour 14:21 UTC), station_etat_flux au 2026-10-29 13:00 UTC (mis à jour 14:24 UTC).
- Commande : `make charger-bronze ARGS="--table station_etat_flux --max-fenetres 48 --max-appels 3"`. Précaution de lancement (pas une règle technique) : entre :02 et :08 d'un quart d'heure pour un lot qui contient des données, entre :02 et :11 pour un lot vide.
- Mesures : démarrage à froid de l'entrepôt 10,6 s et 11,0 s (deux observations) ; environ 0,9 à 1,5 s par fenêtre vide ; une fenêtre de 25 067 lignes passe sans problème ; mémoire d'airflow stable à 2,3 Gio pendant les lots.

### Constats Databricks
- `execute_statement` sur un entrepôt arrêté est refusé (`BAD_REQUEST`) : il faut `warehouses.start` puis attendre `RUNNING` (`assurer_entrepot` le fait). Cause : hypothèse, non établie.
- Littéral `TIMESTAMP '...+00:00'` accepté, fuseau traité (806 lignes avec des bornes en heure de Paris converties).
- `COPY INTO` : `_metadata.file_path` dans le `SELECT` et `FILES` avec `FROM (SELECT ...)` fonctionnent ; les noms de `FILES` sont relatifs au dossier source ; `_fichier_source` porte le préfixe `dbfs:`.
- Un fichier déjà chargé est ignoré par `COPY INTO` (documentation lue) : la comparaison des comptes de plage est le garde-fou contre une divergence silencieuse.
- Le Parquet d'une même fenêtre est identique à l'octet (vérifié à plusieurs heures d'intervalle).

### Méthode de lancement réel
- `make charger-bronze` : inclut `.env` pour cette seule cible, passe les quatre `DATABRICKS_*` par nom au conteneur jetable (aucune valeur dans la commande), installe `databricks-sdk==0.156.0` dans ce conteneur (environ 3 s) avec les contraintes d'Airflow 3.0.6, puis lance `python -m ingestion.charger_bronze`. Aucune valeur n'est affichée.
- `databricks-sdk` 0.162.0 exige `certifi>=2026.10.19`, alors que les contraintes d'Airflow 3.0.6 imposent 2025.8.3 : seule la 0.156.0 passe.
- Environnement Python de l'image : `sys.prefix` vaut `/home/airflow/.local` ; `pip install --user` y est refusé.
- Règle de contrôle : avant chaque lot, lire le total de la table et calculer l'attendu à partir du total mesuré plus le `COUNT` Postgres de la plage. Ne jamais recopier un attendu (erreur du 13/11 : les 33 180 lignes du 23/10 avaient été oubliées).
- Scripts de lancement hors dépôt dans un dossier scratch local, chemin non versionné. Le dépôt est la source de vérité : ne pas en dépendre.

### À faire ensuite
1. Finir `station_etat_flux` (ci-dessus).
2. Petits changements de `charger_bronze` : afficher les noms de fichiers envoyés (troncature au-delà de 10 noms) et la durée rendue par `assurer_entrepot` (objet de suivi optionnel). Tests et mutations décrits dans le rapport de CC du 13/11.
3. Optimisation du comptage seulement si le coût le justifie : une requête par plage avec `GROUP BY date_trunc('hour', collecte_ts)`.
4. DAG de chargement (imports du SDK dans les fonctions, `catchup=False`, `max_active_runs=1`) qui démarre l'entrepôt avec `assurer_entrepot` avant tout SQL, puis la recréation unique d'airflow (`pg_dump` frais, SDK dans l'image, base de métadonnées neuve, connexion `AIRFLOW_CONN_DATABRICKS`, port 8081 sur 127.0.0.1), accord à redemander.
5. Makefile : ajouter `test_chargement_databricks.py`, `test_adaptateurs_databricks.py` et `test_charger_bronze.py` aux tests de l'hôte (commit `build:` séparé).
6. À décider : index sur `station_etat_flux.collecte_ts` si l'export ralentit.
7. Mettre à jour les sections 1 et 2 de ce fichier (tête de `origin/main`, nombre de tests, identifiants, mémoire).

### Tests et commits
- `make test-tout` : conteneur 326 passés et 2 ignorés, hôte 73 passés (15:28, code retour 0).
- Commits de J5 poussés le 2026-11-13 jusqu'à b4f1a1a :
  - `b4f1a1a` build: cible make charger-bronze et script de lancement
  - `a5aaa05` feat(ingestion): commande de chargement du bronze
  - `fa99799` feat(ingestion): adaptateurs Databricks pour l'orchestration
  - `05b3531` feat(ingestion): orchestration de l'export par fenêtres
  - `4323122` docs(handoff): fin du 1er jour de J5
  - `df7149b` feat(ingestion): couche Databricks du chargement (SQL, chemins, envoi)
  - `68f2c0e` feat(ingestion): export d'une fenêtre en Parquet mémoire
  - `7a8ec03` feat(ingestion): table et fonctions de curseur d'export
  - `aae57b0` feat(ingestion): fenêtres d'export à bornes semi-ouvertes
  - `e2ac6da` build: databricks-sdk 0.156.0 (contraintes d'Airflow 3.0.6)
  - `4de9de5` docs(handoff): fin de J4

## 1. Prochaine séance et reprises sans séance

### Prochain chargement du bronze
- Curseurs actuels au 2026-12-22 10:00 pour les deux tables (bloc 0) ; bronze à 669 160 (`prix_flux`) et 56 509 (`station_etat_flux`) au 22/12 12:24.
- Borne de fin d'un chargement : heure pleine de (heure de départ moins 2 h), heure courante et non logical_date (`ingestion/fenetres.py`) ; départ à 12:20 : borne du jour à 10:00. Un rejeu à la reprise (run de 12:20 manqué pendant une pause) part au démarrage de la pile : borne = heure pleine du démarrage moins 2 h.
- Attendus, par table, au moment du chargement attendu : total lu (`make lire-bronze`) + COUNT Postgres sur [curseur lu dans `export_curseur`, borne[, calculés dans le shell ; jamais depuis un total ou une borne écrits la veille (`learnings.md`, 22/12). Contre-calcul conseillé : total de référence + COUNT depuis son ancienne borne.

### Prochaine séance (J11)
1. Reprise (points 1 à 5 ci-dessous) et `git ls-remote origin refs/heads/main` ; identifiants égaux à la section 2, StartedAt et FinishedAt relevés.
2. Export de l'app Qlik.
3. Fichier versionné des expressions des objets Qlik, relu contre l'app : dimension `Date(jour,'DD/MM')`, axe Min/Max, couleurs de la variation, sous-titres, notes (réglages du 19/12 non versionnés).
4. README v1 et captures de `docs/images/` (commit 5 de la spec J11 ; mesures de rupture par `vRupturesTemp*` seulement).

Deck de présentation (hors dépôt, artefact claude.ai) : mis à jour hors dépôt (relevé par l'utilisateur) ; valeurs prix et niveau de vie dans `J11.md` (22/12).

Tout ce qui précède avant le 31/12 : essai Qlik et secret OAuth jusqu'au 31/12. Aucune requête Qlik vers Databricks entre 12:15 et la fin de `transformation_dbt`.

### Après chaque chargement du bronze
- Build automatique : `transformation_dbt`, déclenché par l'Asset `carburant_bronze` émis par `controler`, lance `dbt build --select dim_station fct_ruptures fct_prix int_prix__station_jour mart_prix_commune_jour mart_prix_territoire_jour` (6 modèles depuis le 01/12, 86 nœuds le 01/12 : 6 modèles, 55 tests de données, 25 unit tests ; parents en table et enfants ensemble ; un enfant reconstruit seul casse son `relationships`, J9).
- Build manuel (`make dbt ARGS="build --select dim_station fct_ruptures fct_prix int_prix__station_jour mart_prix_commune_jour mart_prix_territoire_jour"`) seulement en séance, et seulement si les deux tentatives de `transformation_dbt` ont échoué ; jamais entre 12:15 et la fin du run `chargement_bronze`, ni pendant un run de `transformation_dbt` (vérifier par `list-runs` : aucun running).
- Contrôle en séance : attendus recalculés (`docs/journal/J7_stop0/m4.sql` (`versions_dim_services_tries`), `docs/journal/J8_stop0/attendu_fct.sql` (`evenements`), `docs/journal/J9_stop0/attendu_fct.sql`, `attendu_mart.sql`) et relectures `docs/journal/J9_stop0/relu_*.sql`, par `make dbt ARGS="--quiet show --output json --limit 50 --inline ..."` (requête mise sur une ligne, sorties dans le scratchpad ; limite 50 depuis le 16/12 : `page1_controles.sql` et `ruptures_temporaires_par_carburant.sql` rendent 6 lignes, `jours_fenetres.sql` 12, tronquées par `--limit 5`). Comptes territoriaux : attendus `docs/journal/J11_stop0/attendu_territoire.sql` et `attendu_territoire_non_publiables.sql`, relus `docs/journal/J11_stop0/relu_territoire.sql` ; ces fichiers contiennent `ref('...')` : version sur une ligne passée par `tr "'" '"'` et entourée d'apostrophes dans `--inline '...'`.

### Reprises sans séance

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
- Prochaine reprise au plus tard 48 h après le `make pause` du 22/12 (règle des 48 h ; heure de la pause à relever par FinishedAt à la reprise). Pause du 20/12 au 22/12 : 38 h 37 min (bloc 0).
- Si possible, pile en route à 12:20 UTC (13:20 à Paris) : seconde chance pour le chargement si le rejeu échoue.
- Aucune écriture à la main : ni `make charger-bronze`, ni `make dbt`, ni `tasks clear`. Un run de chargement reprend jusqu'à 3 appels de 48 fenêtres (déduit du code, non observé au-delà de 48).
- Pas plus de 48 h sans reprise (garde-fou bloqué après 69 h le 12/11, passé après 42 h le 19/11 à 10,5 %).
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

## 2. État (2026-12-22, dernière mesure : identifiants des conteneurs à 08:13 UTC, curseurs à 12:24 UTC)

- Mise à jour du 22/12 : aucune séance le 21/12 ; conteneurs inchangés (identifiants ci-dessous), redémarrés le 22/12 par l'utilisateur (StartedAt 07:38:26 pour airflow, 07:38:20 pour postgres ; FinishedAt 2026-12-20 17:01:18 et 17:01:18) ; pile arrêtée du 20/12 17:01 au 22/12 07:38 ; tests 569 (18:17:11 à 18:18:09 UTC, code 0) ; `chargement_bronze` `scheduled__2026-12-21T12:20` rejoué le 22/12 de 07:38 à 07:40 et `scheduled__2026-12-22T12:20` en success, `transformation_dbt` en success les deux fois ; bronze à 669 160 et 56 509 lignes, curseurs au **2026-12-22 10:00** (mis à jour à 12:20:29 et 12:20:40) ; `carburant_gold` relu de 18:09 à 18:13 (comptes au bloc 0), jour max 2026-12-19 (20/12 et 21/12 non exploitables) ; Qlik non rechargé le 22/12 (dernier rechargement le 20/12) ; deck mis à jour hors dépôt (relevé par l'utilisateur) ; mémoire d'airflow maximum 2,737 Gio à 12:22:33 pendant le build dbt ; captures dans `docs/images/` non suivies ; secret OAuth de `qlik-lecture` jusqu'au 31/12. État du dépôt : origin/main à 076de60 au début de la séance ; push prévu juste après ce commit, à vérifier par git ls-remote à la reprise.

- Mise à jour du 20/12 : conteneurs inchangés (identifiants ci-dessous), redémarrés le 20/12 par l'utilisateur (StartedAt 11:55:49 pour airflow, 11:55:43 pour postgres ; FinishedAt 2026-12-19 16:37:18 et 16:37:19) ; pile arrêtée du 19/12 16:37 au 20/12 11:55, aucun run de 09:45 ; make test-tout non relancé (aucun code changé, dernier 569 le 19/12) ; `chargement_bronze` `scheduled__2026-12-20T12:20` et `transformation_dbt` en success ; bronze à 645 430 et 55 261 lignes, curseurs au 2026-12-20 10:00 (mis à jour à 12:20:46 et 12:21:10) ; `carburant_gold` relu de 12:25 à 12:27 (comptes au bloc 0a), jour max 2026-12-19, gold arrêté au 19/12 16:30 ; Qlik rechargé vers 16:50 UTC sur le gold du 20/12 (relevé par l'utilisateur) : Reference 1, Territoire 21 633, CommuneJour 707 413, Commune 34 920, RupturesTemporaires 2 693, 0 clé synthétique, Finished successfully ; Territoire, CommuneJour et RupturesTemporaires égaux aux valeurs de S7. Valeurs des pages 1 et 2 non relevées ; mémoire d'airflow maximum 2,599 Gio à 12:22:49 pendant le build dbt ; captures dans `docs/images/` non suivies ; secret OAuth de `qlik-lecture` jusqu'au 31/12. Commit 076de60, poussé (git ls-remote le 22/12 à 08:13:28).

- Mise à jour du 19/12 : conteneurs inchangés (identifiants ci-dessous), redémarrés le 19/12 (StartedAt 08:34:20 pour airflow, 08:34:17 pour postgres ; FinishedAt 2026-12-18 16:48:29 et 16:48:29) ; tests 569 (12:56:36 à 12:57:35 UTC, code 0) ; entrepôt refusé de 08:58 à 12:46 (cause inconnue), démarré à la main dans l'interface à 13:01:59 (relevé par l'utilisateur) ; `chargement_bronze` `scheduled__2026-12-19T12:20` failed, rattrapé par `manual__2026-12-19T13:23:15...` (success) ; bronze à 644 696 et 55 143 lignes, curseurs au **2026-12-19 11:00** (mis à jour à 13:23:53 et 13:24:20) ; `carburant_gold` relu après 13:27 (comptes au bloc 0b), jour max 2026-12-18 ; Qlik rechargé vers 15:15 (relevé par l'utilisateur) ; mémoire d'airflow maximum 2,671 Gio à 13:26:03 pendant le build dbt ; captures dans `docs/images/` non suivies ; secret OAuth de `qlik-lecture` jusqu'au 31/12. Commit 5725c9d, poussé (git ls-remote le 20/12 entre 11:58:33 et 11:58:58).

- Mise à jour du 18/12 : conteneurs inchangés (identifiants ci-dessous), redémarrés le 18/12 (StartedAt 07:12:33 pour airflow, 07:12:28 pour postgres ; FinishedAt 2026-12-17 16:28:21 et 16:28:21) ; tests 569 (12:47:02 à 12:47:40 UTC, code 0) ; bronze à 630 854 et 54 557 lignes, curseurs au 2026-12-18 10:00 (mis à jour à 12:20:51 et 12:21:20) ; `carburant_gold` relu de 12:24 à 12:27 (comptes au bloc 0c), jour max 2026-12-17 ; mémoire d'airflow maximum 2,772 Gio à 12:22:10 pendant le build dbt (2,545 Gio juste après `make test-tout`) ; secret OAuth de `qlik-lecture` jusqu'au 31/12. Commit 240aaf9, poussé (git ls-remote le 19/12 à 08:58).

- Mise à jour du 17/12 : conteneurs inchangés (identifiants ci-dessous), redémarrés le 17/12 (StartedAt 07:30:17 pour airflow, 07:30:11 pour postgres ; FinishedAt 2026-12-16 18:17:43 et 18:17:43) ; tests 569 (12:47:01 à 12:47:55 UTC, code 0) ; bronze à 613 584 et 53 933 lignes, curseurs au 2026-12-17 10:00 (mis à jour à 12:20:55 et 12:21:28) ; `carburant_gold` relu de 12:24 à 12:29 (comptes au bloc 0d), jour max 2026-12-16 ; mémoire d'airflow maximum 2,826 Gio à 12:23:13 pendant le build dbt (tests lancés après la fin de la boucle mémoire) ; secret OAuth de `qlik-lecture` jusqu'au 31/12. Commit e79dfbe, poussé (git ls-remote le 18/12 à 07:33).

- Mise à jour du 16/12 : conteneurs inchangés (identifiants ci-dessous), redémarrés le 16/12 (StartedAt 07:13:12 pour airflow, 07:13:06 pour postgres ; FinishedAt 2026-12-15 16:34:00 et 16:34:00) ; tests 569 (12:31 à 12:32 UTC, code 0) ; bronze à 596 866 et 53 158 lignes, curseurs au 2026-12-16 10:00 (mis à jour à 12:20:58 et 12:21:28) ; `carburant_gold` relu de 12:24 à 12:28 (comptes au bloc 0e), jour max 2026-12-15 ; mémoire d'airflow maximum 2,855 Gio à 12:31:16 pendant `make test-tout` (2,84 Gio à 12:22:30 pendant le build dbt) ; secret OAuth de `qlik-lecture` jusqu'au 31/12. Commit 2fc94c6, poussé (git ls-remote le 17/12 à 08:10).

- Mise à jour du 15/12 : conteneurs inchangés (identifiants ci-dessous), redémarrés le 15/12 (StartedAt 06:52:28 pour airflow, 06:52:22 pour postgres ; FinishedAt 2026-12-14 15:37:43 et 15:37:44) ; tests 569 (12:31 UTC, tous verts) ; bronze à 580 205 et 52 270 lignes, curseurs au 2026-12-15 10:00 (mis à jour à 12:20:55 et 12:21:28) ; `carburant_gold` relu de 12:24 à 12:29 (comptes au bloc 0f), jour max 2026-12-14 ; mémoire d'airflow maximum 2,855 Gio à 12:23:19 pendant le build dbt ; secret OAuth de `qlik-lecture` jusqu'au 31/12. Commit fd3690b, poussé (git ls-remote le 16/12 à 08:00).

- Mise à jour du 14/12 : conteneurs inchangés (identifiants ci-dessous) ; reprise du 13/12 par l'utilisateur (premier run 08:56:12, FinishedAt 2026-12-13 14:17:19 pour airflow, 14:17:20 pour postgres), redémarrés le 14/12 (StartedAt 06:57:32 pour airflow, 06:57:26 pour postgres) ; tests 569 (15:08 à 15:09 UTC, code 0) ; bronze à 561 961 et 50 965 lignes, curseurs au 2026-12-14 10:00 (mis à jour à 12:20:56 et 12:21:29) ; `carburant_gold` relu de 12:50 à 12:54 (comptes au bloc 0g), jour max 2026-12-13 ; mémoire d'airflow maximum 2,881 Gio à 12:23:32 pendant le build dbt ; entrepôt refusé de 11:41 à 11:53 (cause inconnue) ; secret OAuth de `qlik-lecture` jusqu'au 31/12. Commit `de32fcc`, poussé (`git ls-remote` le 15/12 à 07:56).

- Mise à jour du 11/12 : conteneurs inchangés (identifiants ci-dessous), redémarrés le 11/12 (StartedAt 06:41:36 pour airflow, 06:41:30 pour postgres ; FinishedAt 2026-12-10 16:18:00 et 16:18:01) ; tests 569 (12:46 à 12:47 UTC, code 0) ; bronze à 535 758 et 49 290 lignes, curseurs au 2026-12-11 10:00 (relus à 12:24) ; `carburant_gold` relu de 12:25 à 12:28 (comptes au bloc 0h) ; mémoire d'airflow maximum 2,727 Gio à 12:23:23 pendant le build dbt ; commit `1832cd0` ; veille du poste coupée en permanence ; secret OAuth de `qlik-lecture` jusqu'au 31/12.

- Mise à jour du 10/12 : conteneurs inchangés (identifiants ci-dessous), redémarrés le 10/12 (StartedAt 07:21:13 pour airflow, 07:21:07 pour postgres ; FinishedAt 2026-12-09 17:17:22 et 17:17:23) ; tests 569 (15:50 UTC, code 0) ; bronze à 518 020 et 48 542 lignes, curseurs au 2026-12-10 10:00 (relus à 13:40) ; `carburant_gold` relu de 13:40 à 13:43 (comptes au bloc 0i) ; mémoire d'airflow maximum 2,654 Gio à 12:22:24 pendant le build dbt ; aucun commit de code ; secret OAuth de `qlik-lecture` jusqu'au 31/12.

- Mise à jour du 09/12 : conteneurs inchangés (identifiants ci-dessous), redémarrés le 09/12 (StartedAt 07:26:46 pour airflow, 07:26:40 pour postgres ; FinishedAt 2026-12-08 18:10:26 et 18:10:27) ; tests 569 (14:23 à 14:24 UTC, code 0 ; `make test-bootstrap` 79) ; bronze à 501 567 et 47 710 lignes, curseurs au 2026-12-09 10:00 (relus à 12:36) ; `carburant_gold` relu de 12:36 à 12:39 (comptes au bloc 0j) ; mémoire d'airflow maximum 2,658 Gio à 12:23:11 pendant le build dbt ; commit `ea305fc` ; secret OAuth de `qlik-lecture` jusqu'au 31/12.

- Mise à jour du 08/12 : conteneurs inchangés (identifiants ci-dessous), redémarrés le 08/12 (StartedAt 07:24:11 pour airflow, 07:24:06 pour postgres ; FinishedAt 2026-12-07 16:54:30 et 16:54:31) ; tests 568 (17:33 à 17:34 UTC, code 0 ; `make test-bootstrap` 78) ; bronze à 483 325 et 46 691 lignes, curseurs au 2026-12-08 10:00 (relus à 12:55) ; `carburant_gold` relu de 12:56 à 12:58 (comptes au bloc 0k) ; mémoire d'airflow pendant le build non relevée (2,394 Gio à 12:54:31) ; commits `6e8eb97`, `f7edb79`, `3ed741a`, `fa67844`, `8d1df47` ; `databricks/grants_qlik_lecture.sql` et `qlik/chargement.qvs` versionnés avec leurs gardes.

- Mise à jour du 07/12 : conteneurs inchangés (identifiants ci-dessous), redémarrés le 07/12 (StartedAt 08:09:35 pour airflow, 08:09:29 pour postgres ; FinishedAt 2026-12-06 16:13:59) ; tests 563 (16:48 à 16:49 UTC, code 0) ; bronze à 467 680 et 45 283 lignes, curseurs au 2026-12-07 10:00 (relus à 12:35) ; `carburant_gold` relu de 12:36 à 12:38 (comptes au bloc 0l) ; mémoire d'airflow maximum relevé 2,695 Gio à 12:23:26 pendant le build dbt ; `chargement_bronze` failed les 02/12 et 03/12, rattrapé le 04/12 (72 fenêtres, relevé par l'utilisateur) ; principal de service `qlik-lecture` (Databricks SQL access seul, USE CATALOG sur `workspace`, USE SCHEMA et SELECT sur `workspace.carburant_gold`, Can use sur l'entrepôt ; secret OAuth, durée non relevée) et connexion Qlik `databricks_carburant_gold` (espace personnel) en place (relevé par l'utilisateur) ; essai Qlik jusque vers le 31/12 ; `make pause` non lancé par CC, état à relever par `docker ps -a` à la reprise.

- Mise à jour du 01/12 : conteneurs inchangés (identifiants ci-dessous), redémarrés le 01/12 (StartedAt 06:48:50 pour airflow, 06:48:44 pour postgres) ; tests 563 (16:03 à 16:04 UTC, code 0) ; bronze à 386 592 et 40 844 lignes, curseurs au 2026-12-01 10:00 (relus à 12:24) ; `carburant_gold` relu de 12:24 à 12:26 (comptes au bloc 0m) ; `int_prix__station_jour` et `mart_prix_territoire_jour` dans la chaîne quotidienne ; mémoire d'airflow maximum relevé 2,734 Gio à 12:23:05 pendant le build dbt ; `make pause` prévu en fin de séance après le push, heure dans le rapport de fin de séance (à relever par `docker ps -a` à la reprise).
- Mise à jour du 30/11 : conteneurs inchangés (identifiants ci-dessous), redémarrés le 30/11 (StartedAt 06:21:54 pour airflow, 06:21:48 pour postgres) ; tests 563 (16:12 UTC, code 0) ; bronze à 369 307 et 39 311 lignes, curseurs au 2026-11-30 10:00 (relus à 15:26) ; `carburant_silver` : vue `int_prix__station_jour` en plus ; `carburant_gold` relu de 13:13 à 13:14 (comptes au bloc 0n) ; `carburant_gold` : table `mart_prix_territoire_jour` en plus (16:11, 9 763 lignes, hors chaîne jusqu'à 5.3) ; mémoire d'airflow 2,34 Gio à la reprise, 2,36 Gio à 15:41, non relevée pendant les builds dbt.
- Mise à jour du 27/11 : conteneurs inchangés (identifiants ci-dessous), redémarrés le 27/11 (StartedAt 07:38:00 pour airflow, 07:37:54 pour postgres) ; tests 563 (13:23 UTC, code 0) ; bronze à 342 463 et 37 557 lignes, curseurs au 2026-11-27 10:00 ; `carburant_gold` relu de 13:19 à 13:22 (comptes au bloc 0o) ; mémoire d'airflow maximum relevé 2,702 Gio pendant le build dbt.
- Mise à jour du 26/11 : airflow recréé à 11:01 (`4f3988e13a11...`, créé 2026-11-26T11:01:28Z, image `sha256:5875415f...` avec `/opt/dbt-venv` et `dbt/` monté en `ro`) ; postgres inchangé (`9b3b0a0f...`) ; ancienne image `sha256:3e865283...` (sans tag) gardée pour le retour arrière, suppression à décider ; DAG actifs : `collecte_flux`, `chargement_bronze`, `transformation_dbt` ; tests 563 (`make test` 485, `make test-bootstrap` 73, `make test-dbt-garde` 5 ; 12:56 UTC, code 0) ; bronze à 322 600 et 36 948 lignes, curseurs au 2026-11-26 10:00 ; `carburant_gold` relu à 12:25 (comptes au bloc 0p) ; mémoire d'airflow 1,788 Gio à 11:02, maximum relevé 2,603 Gio pendant le build dbt.
- Mise à jour du 25/11 : image du service `observatoire-carburant-airflow` construite le 25/11 (`sha256:5875415f...`, 3,91 GB) ; tests 556 (25/11) ; détail au bloc 0q.
- Collecte en marche (DAG `collecte_flux`, toutes les 15 minutes, `catchup=False`) ; runs de 14:00, 14:15 et 14:30 UTC le 17/11 en `success`. `chargement_bronze` actif (12:20 UTC chaque jour), run du 17/11 de 12:20 en `success` (12:20:00 à 12:21:31).
- Tests : `make test` (conteneur) 458, `make test-bootstrap` (hôte) 73, `make test-dbt-garde` (hôte, `.venv-dbt`) 4, soit **535** pour `make test-tout` (17/11 14:31 UTC, code retour 0).
- Dépôt : `origin/main` à `052cbb1` au début de la séance du 24/11 ; commits du 24/11 listés au bloc 0r ; push prévu juste après ce commit, à vérifier par `git ls-remote` à la reprise.
- Mise à jour du 24/11 : tests 540 ; `carburant_gold` (comptes relus de 12:46 à 12:49 UTC) : tables `dim_commune` (34 920, non reconstruite le 24/11), `dim_station` (11 506), `fct_ruptures` (41 095), `fct_prix` (288 988), `mart_prix_commune_jour` (224 961) ; bronze à 288 988 et 35 461 lignes (14:01 UTC), curseurs au 2026-11-24 10:00 ; détail au bloc 0r.
- Mise à jour du 23/11 : tests 540 (15:58 UTC) ; `carburant_gold` : tables `dim_commune` (34 920), `dim_station` (11 498), `fct_ruptures` (40 596) ; `carburant_silver` : vue `int_ruptures__observations` en plus ; détail au bloc 0s.
- Mise à jour du 19/11 : tests 535 (17:31 UTC), bronze à 233 649 et 31 799 lignes (16:05 UTC), curseurs au 2026-11-19 10:00, détail au bloc 0t ; le reste de cette section date du 17/11.
- dbt (24/11) : `carburant_silver` : 7 vues de staging, les vues `int_stations__commune` et `int_ruptures__observations` ; `carburant_gold` : les tables `dim_commune`, `dim_station`, `fct_ruptures`, `fct_prix` et `mart_prix_commune_jour`, publiques sous contract. Variables du projet : `cog_millesime`, `filosofi_millesime`, `prix_plausible_min` (0.5), `prix_plausible_max` (3.5), `ecart_midi_max_minutes` (30), `prix_age_max_jours` (90). Détail au bloc 0r.
- Bronze : `prix_flux`, `station_etat_flux` et les 5 tables `ref_*` (SHOW TABLES du 17/11 à 10:48 UTC). SHOW SCHEMAS : 10 noms, inchangés le 17/11 (relus à 13:10 et 13:17 UTC).
- Lots Parquet : `charger` ne supprime plus ses fichiers (logique dans `ingestion/lots.py`). `purger_lots` (âge supérieur à 48 h ET prix par clé et états par station et hash retrouvés dans Postgres, confirmation écrite dans `purge_journal.jsonl`) **n'est branchée nulle part**. `data/lots` grossit (16:31 : 78 fichiers, 193 168 Kio ; les 48 fichiers du 09/11 pèsent 137 590 639 octets ; extrapolation, non mesurée sur 24 h : environ 550 Mo par jour). Les 20 lots d'avant le 09/11 (12 retrouvés par contenu dont 7 lots du 05/11 dont les états avaient été bloqués par le garde-fou, 8 du 23/10 avec une `maj` décalée de 2 h) ne sont ni rechargés ni purgés (décision de l'utilisateur).
- Tables de référence dans la base `collecte` : `ref_cog_commune` 37 496 lignes (millésime 2026), `ref_cog_departement` 101, `ref_cog_region` 18, `ref_filosofi_commune` 34 813 lignes (millésime 2023, 34 768 communes plus 45 arrondissements). Clé de `ref_filosofi_commune` : (`millesime`, `geo_object`, `codgeo`).
- Databricks (catalogue `workspace`) : schémas `carburant_bronze`, `carburant_silver`, `carburant_gold` et Volume `carburant_bronze.depot` créés le 06/11 ; dossier `referentiels/` du Volume (un Parquet par table et par chargement, les anciens restent : `ref_cog_region` en a deux). Les 7 schémas existants (`bronze`, `silver`, `gold`, `ci_silver`, `ci_gold`, `default`, `information_schema`) sont inchangés. Token valide jusqu'au 2027-06-17 (information de l'utilisateur).
- Airflow : `AIRFLOW__CORE__PARALLELISM=2` (commit `0695b7c`). Métadonnées sur la base Postgres `airflow` depuis le 16/11 13:05 UTC (historique des runs antérieur perdu, ancienne base sauvegardée).
- Pile EnergiScope : projet terminé et publié, ses 7 conteneurs sont à `restart=no` et arrêtés. `make reprise` avertit si une autre pile compose tourne.
- Sauvegardes (`data/backups`, ignoré par git) : `collecte_20261126T100628Z.dump` (13 485 288 octets) et `airflow_20261126T100628Z.dump` (247 173 octets), avant la recréation du 26/11, empreintes au bloc 0p ; `collecte_20261116T124713Z.dump` et `airflow_20261116T124713Z.dump` (avant la bascule du 16/11) ; `collecte_20261108T145530Z.dump` (6 974 655 octets, UTC), pris à l'arrêt propre du 08/11 ; `collecte_20261106T130019Z.dump` (avant la recréation d'airflow) ; `collecte_20261105T143645Z.dump`. Faire un `pg_dump` frais avant toute recréation.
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
- Freshness des sources bronze sur `collecte_ts` (fraîcheur de la donnée, pas `_charge_ts`) : warn 28 h, error 52 h (calcul au bloc 0v).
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
make reprise                             up -d --no-recreate, unpause si besoin, 5 runs, comptes, 5 passages, autres piles, mémoire et PIDS, verdict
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
- J11 : 10/12, carte de la page 2 : un seul département dessiné sous Bretagne : clos le 11/12, cause établie (couche colorée par mesure sans les lignes à 0 ; hypothèse de la dimension réfutée), corrigée par une couche de fond (bloc 0h, `learnings.md`).
- J11 : 10/12, F3 : départements du maximum (écart 73, ruptures 67) lus par `max_by`, ex aequo non contrôlés.
- J11 : 10/12, page 1 : fenêtre précédente (26/11 au 02/12) à 5 jours sur 7 : clos le 11/12, cause établie (28 et 29/11 absents du mart, `J11_stop0/jours_fenetres.sql`) ; la variation compare 7 jours à 5 tant que ces jours sont dans la fenêtre.
- J11 : 09/12, carte de la page 2 : seuls les départements avec au moins une rupture sont dessinés : clos le 11/12, cause établie (valeurs 0 non dessinées par la couche colorée par mesure), corrigée par une couche de fond.
- J11 : 09/12, barres de la page 2 : Indre absente sous Centre-Val de Loire : clos le 11/12, cause établie (défilement désactivé), corrigée (6 barres, Indre à 6,85 €).
- J11 : 09/12, nuage : « 5.6k dimension values » contre 5 501 communes du jour de référence avec niveau de vie ; KPI de contrôle non relevé.
- J11 : 09/12, deux lignes « lance a » dans le relevé mémoire, une seule boucle a écrit : cause inconnue.
- J11 : 08/12, mémoire d'airflow pendant le build de 12:21 à 12:23 non relevée (bloc de surveillance non lancé).
- J11 : 08/12, sous gazole, KPI ruptures 2 984 et 969 au lieu de 3 081 et 975 : cause établie et corrigée le 09/12 (bloc 0j, `ea305fc`).
- J11 : 08/12, « Always one selected value » non trouvé dans Qlik (sélection du carburant en mode Replace) ; 11/12 : sélection du carburant non verrouillée, cause d'un écart carte et KPI (`learnings.md`) ; jetons de sélection visibles dans toute capture de relevé.
- J11 : heure de la ligne « Mise à jour du 26/11 » de la section 2 (« relu à 12:25 ») non retrouvée au bloc 0p.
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
