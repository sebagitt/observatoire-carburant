-- Droits du principal de service qlik-lecture (H2, J11_spec 9e), appliqués le 07/12 dans l'interface.
-- <QLIK_APPLICATION_ID> : Application ID du principal, jamais écrit dans le dépôt.
-- Hors SQL : entitlement « Databricks SQL access » seul ; « Can use » sur l'entrepôt (interface).
-- Fichier de référence exécuté à la main, jamais par make.
GRANT USE CATALOG ON CATALOG workspace TO `<QLIK_APPLICATION_ID>`;
GRANT USE SCHEMA ON SCHEMA workspace.carburant_gold TO `<QLIK_APPLICATION_ID>`;
GRANT SELECT ON SCHEMA workspace.carburant_gold TO `<QLIK_APPLICATION_ID>`;

-- Contrôle en lecture seule, relevé le 07/12 : carburant_gold 2 lignes, carburant_bronze 0 ligne.
-- SHOW GRANTS ON SCHEMA workspace.carburant_gold;
-- SHOW GRANTS ON SCHEMA workspace.carburant_bronze;
