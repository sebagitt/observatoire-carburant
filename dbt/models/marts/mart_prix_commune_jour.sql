-- Prix par commune, carburant et jour : prix en vigueur à 12:00 de Paris, jours exploitables seulement.
with communes as (
    select commune_code, niveau_vie_median_eur
    from {{ ref('dim_commune') }}
),

hors_rupture as (
    select jour, midi_utc, station_id, carburant, prix_eur_litre, commune_code
    from {{ ref('int_prix__station_jour') }}
),

agrege as (
    select
        commune_code,
        carburant,
        jour,
        count(*) as nb_stations,
        cast(percentile(prix_eur_litre, 0.5) as decimal(7, 4)) as prix_median_eur,
        min(prix_eur_litre) as prix_min_eur,
        max(prix_eur_litre) as prix_max_eur
    from hors_rupture
    group by commune_code, carburant, jour
)

select
    a.commune_code,
    a.carburant,
    a.jour,
    a.nb_stations,
    a.prix_median_eur,
    a.prix_min_eur,
    a.prix_max_eur,
    c.niveau_vie_median_eur
from agrege as a
left join communes as c
    on a.commune_code = c.commune_code
