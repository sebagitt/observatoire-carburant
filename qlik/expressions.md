# Expressions du tableau de bord Qlik

Extrait de l'application le 23/12/2026 (export `.qvf` après rechargement de 12:53 UTC). Les variables `v...` sont définies dans [`chargement.qvs`](chargement.qvs), identique au script de l'application à cette date.

Les quatre feuilles supposent un seul carburant sélectionné. Toute mesure de rupture passe par `vRupturesTemp` ou `vRupturesTempAge` : un `Count(rupture_id)` nu suit la commune, pas le carburant.

## Élément principal

Mesure « Prix médian départemental (€/L) », utilisée par la carte de la page 1 :

```text
Only({<niveau={"departement"}, jour={"$(=Date(Max(jour)))"}>} terr_prix_median_eur)
```

## Le prix du plein

### 1. Filtres

Type : `filterpane`

- Filtre « Carburant » : champ `carburant`

### 2. Prix médian France

Type : `kpi`

Mesure (format `0,000 €`) :

```text
=If(GetSelectedCount(carburant) = 1, $(vPrixFranceJour))
```

Libellé calculé :

```text
='Prix médian France au ' & Date(Max(jour))
```

Note (calculée) :

```text
Capitalize(Only(carburant)) & ', au ' & Date(Max(jour), 'DD/MM/YYYY')
```

### 3. Plein de 50 L

Type : `kpi`

Mesure « Plein de 50 L » (format `0,00 €`) :

```text
=If(GetSelectedCount(carburant) = 1, $(vPrixFranceJour) * 50)
```

Note (calculée) :

```text
'Au prix médian France du ' & Date(Max(jour))
```

### 4. Variation sur 7 jours

Type : `kpi`

Mesure (format `+0,0 %;-0,0 %`) :

```text
=If(GetSelectedCount(carburant) = 1 and $(vJoursRecents) >= 3 and $(vJoursPrecedents) >= 3, $(vMoyRecente) / $(vMoyPrecedente) - 1)
```

Couleur conditionnelle : `{"limits": [{"value": 0, "gradient": false}], "paletteColors": [{"color": "#2e7d32"}, {"color": "#c62828"}]}`

Note (calculée) :

```text
='Du ' & Date(Max(jour) - 6, 'DD/MM') & ' au ' & Date(Max(jour), 'DD/MM')
 & ' (' & $(vJoursRecents) & ' j) contre ' & Date(Max(jour) - 13, 'DD/MM')
 & ' au ' & Date(Max(jour) - 7, 'DD/MM') & ' (' & $(vJoursPrecedents) & ' j)'
```

### 5. Prix médian par département (€/L)

Type : `map`

Sous-titre (calculé) :

```text
'Au ' & Date(Max(jour), 'DD/MM/YYYY') & ' ; plus foncé = plus cher'
```

Couche 1 (`AreaLayer`) :

- Dimension : `carte_departement_code`
- Localisation : `[carte_departement_code]`
- Portée : pays `'France'` (apostrophes comprises), type `AADM2`
- Couleur : mode `byMeasure`, automatique `False`, mesure « Prix médian départemental (€/L) »

### 6. Prix médian France depuis le 23/10 (€/L)

Type : `linechart`

Dimension :

```text
=Date(jour, 'DD/MM')
```

Mesure :

```text
=Only({<niveau={"france"}>} terr_prix_median_eur)
```

Axe `measureAxis`, plage `minMax` :

```text
min : =Floor(Min(Aggr(Only({<niveau={"france"}>} terr_prix_median_eur), jour)) * 20) / 20
max : Ceil(Max(Aggr(Only({<niveau={"france"}>} terr_prix_median_eur), jour)) * 20) / 20
```

## Territoires et pouvoir d'achat

### 1. Filtres

Type : `filterpane`

- Filtre « Carburant » : champ `carburant`

- Filtre « Région » : champ `region_nom`

### 2. Écart sur un plein 50 L

Type : `kpi`

Mesure (format `# ##0,00 €`) :

```text
Max({<niveau={"departement"}, jour={"$(=Date(Max(jour)))"}, territoire_code=p(departement_code)>} terr_ecart_plein_50l_eur)
```

Note (calculée) :

```text
='Département le plus dispersé : ' & FirstSortedValue({<niveau={"departement"}, jour={"$(=Date(Max(jour)))"}, territoire_code=p(departement_code)>} territoire_nom, -terr_ecart_plein_50l_eur) & ', au ' & Date(Max(jour))
```

### 3. Ruptures récentes

Type : `kpi`

Mesure « Ruptures temporaires récentes » (format `# ##0`) :

```text
=$(vRupturesTempAge)
```

Note (calculée) :

```text
='Moins de ' & vSeuilAgeRuptureJours & ' jours ; ' & $(vRupturesTemp) & ' en cours au total'
```

### 4. Où changer de station fait économiser le plus (plein de 50 L)

Type : `barchart`

Dimension :

```text
territoire_nom
```

Mesure « Écart sur 50 L (€) » (format `# ##0,00 €`) :

```text
Only({<niveau={"departement"}, jour={"$(=Date(Max(jour)))"}, territoire_code=p(departement_code)>} terr_ecart_plein_50l_eur)
```

Condition de calcul :

```text
GetSelectedCount(carburant) = 1
```

Note :

```text
Écart entre les 10 % de stations les plus chères et les 10 % les moins chères
```

### 5. Prix du jour et niveau de vie, par commune

Type : `scatterplot`

Dimension :

```text
=commune_nom & ' (' & commune_code & ')'
```

Mesure « Niveau de vie médian (€/an) » (format `# ##0 €`) :

```text
Only(commune_niveau_vie_median_eur)
```

Mesure « Prix médian (€/L) » (format `# ##0,00 €`) :

```text
Avg({<jour={"$(=Date(Max(jour)))"}>} commune_prix_median_eur)
```

Mesure « Stations » (format `# ##0`) :

```text
Sum({<jour={"$(=Date(Max(jour)))"}>} commune_nb_stations)
```

Condition de calcul :

```text
GetSelectedCount(carburant) = 1
```

Sous-titre (calculé) :

```text
=If(GetSelectedCount(region_nom) = 0,
    'Vue France : densité des communes. Choisir une région pour voir chaque commune.',
    'Au ' & Date(Max(jour)) & ' ; communes sans niveau de vie Insee absentes')
```

Axe `yAxis`, plage `minMax` :

```text
min : =Floor(Min(TOTAL Aggr(Avg({<jour={"$(=Date(Max(jour)))"}>} commune_prix_median_eur), commune_code)) * 20) / 20
max : =Ceil(Max(TOTAL Aggr(Avg({<jour={"$(=Date(Max(jour)))"}>} commune_prix_median_eur), commune_code)) * 20) / 20
```

### 6. Titre calculé

Type : `map`

Titre :

```text
='Ruptures temporaires de moins de ' & vSeuilAgeRuptureJours & ' jours, par département'
```

Sous-titre :

```text
Plus foncé = plus de ruptures ; ruptures sans commune connue non placées
```

Couche 1 (`AreaLayer`) :

- Dimension : `departement_code`
- Localisation : `[departement_code]`
- Portée : pays `'France'` (apostrophes comprises), type `AADM2`
- Couleur : mode `byMeasure`, automatique `False`, mesure `$(vRupturesTempAge)`

Couche 2 (`AreaLayer`) :

- Dimension : `=If(Len(departement_code) = 2, departement_code)`
- Localisation : `=If(Len(departement_code) = 2, departement_code)`
- Portée : pays `'France'` (apostrophes comprises), type `AADM2`
- Couleur : mode `primary`, automatique `False`, teinte `#EEEEEE`

## Contrôles

### 1. Dernier jour exploitable

Type : `kpi`

Mesure (format `DD/MM/YYYY`) :

```text
=Date(Max(jour))
```

Note : valeur attendue, relue par une requête dbt et saisie à la main.

### 2. Communes à jour

Type : `kpi`

Mesure (format `# ##0`) :

```text
=Count({<jour={"$(=Date(Max(jour)))"}, commune_niveau_vie_median_eur={"*"}>} DISTINCT commune_code)
```

Note : valeur attendue, relue par une requête dbt et saisie à la main.

### 3. Départements page 1

Type : `kpi`

Mesure :

```text
=Count({<niveau={"departement"}>} DISTINCT carte_departement_code)
```

Note : valeur attendue, relue par une requête dbt et saisie à la main.

### 4. Départements page 2

Type : `kpi`

Mesure :

```text
=Count({<niveau={"departement"}, jour={"$(=Date(Max(jour)))"}>} DISTINCT carte_departement_code)
```

Note : valeur attendue, relue par une requête dbt et saisie à la main.

### 5. Ruptures en cours

Type : `kpi`

Mesure (format `# ##0`) :

```text
=$(vRupturesTemp)
```

Note : valeur attendue, relue par une requête dbt et saisie à la main.

### 6. Dont moins de 7 jours

Type : `kpi`

Mesure (format `# ##0`) :

```text
=$(vRupturesTempAge)
```

Note : valeur attendue, relue par une requête dbt et saisie à la main.

### 7. Piège : comptage nu

Type : `kpi`

Mesure (format `# ##0`) :

```text
Count(rupture_id)
```

Note :

```text
À ne pas utiliser : compte les ruptures de tous carburants des communes concernées
```

### 8. Piège : moins de 7 jours

Type : `kpi`

Mesure (format `# ##0`) :

```text
Count({<rupture_age_jours={"<7"}>} rupture_id)
```

Note :

```text
À ne pas utiliser : même défaut
```

## À propos des données

### 1. Du flux au tableau de bord

Type : `sn-text`

Texte fixe, visible sur la capture de la page.

### 2. Règles métier

Type : `sn-text`

Texte fixe, visible sur la capture de la page.

### 3. Fraîcheur, limites et sources

Type : `sn-text`

Mesure :

```text
=Timestamp(Max({1} reference_ts), 'DD/MM/YYYY hh:mm') & ' UTC'
```

Mesure :

```text
=Date(Max({1} jour), 'DD/MM/YYYY')
```

Texte fixe, visible sur la capture de la page. Les deux mesures y sont insérées.

### 4. Modèle de données

Type : `sn-image`
