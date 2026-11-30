with prix as (
    select jour, station_id, carburant, prix_eur_litre, commune_code
    from {{ ref('int_prix__station_jour') }}
),

communes as (
    select commune_code, departement_code, departement_nom, region_code, region_nom
    from {{ ref('dim_commune') }}
),

base as (
    select
        p.jour,
        p.station_id,
        p.carburant,
        p.prix_eur_litre,
        c.departement_code,
        c.departement_nom,
        c.region_code,
        c.region_nom
    from prix as p
    left join communes as c
        on p.commune_code = c.commune_code
),

par_territoire as (
    select
        'france' as niveau,
        'FR' as territoire_code,
        'France' as territoire_nom,
        carburant,
        jour,
        count(distinct station_id) as nb_stations,
        cast(percentile(prix_eur_litre, 0.5) as decimal(7, 4)) as prix_median_eur,
        cast(percentile(prix_eur_litre, 0.1) as decimal(7, 4)) as prix_p10_eur,
        cast(percentile(prix_eur_litre, 0.9) as decimal(7, 4)) as prix_p90_eur
    from base
    group by carburant, jour

    union all

    select
        'region' as niveau,
        region_code as territoire_code,
        region_nom as territoire_nom,
        carburant,
        jour,
        count(distinct station_id) as nb_stations,
        cast(percentile(prix_eur_litre, 0.5) as decimal(7, 4)) as prix_median_eur,
        cast(percentile(prix_eur_litre, 0.1) as decimal(7, 4)) as prix_p10_eur,
        cast(percentile(prix_eur_litre, 0.9) as decimal(7, 4)) as prix_p90_eur
    from base
    where region_code is not null
    group by region_code, region_nom, carburant, jour

    union all

    select
        'departement' as niveau,
        departement_code as territoire_code,
        departement_nom as territoire_nom,
        carburant,
        jour,
        count(distinct station_id) as nb_stations,
        cast(percentile(prix_eur_litre, 0.5) as decimal(7, 4)) as prix_median_eur,
        cast(percentile(prix_eur_litre, 0.1) as decimal(7, 4)) as prix_p10_eur,
        cast(percentile(prix_eur_litre, 0.9) as decimal(7, 4)) as prix_p90_eur
    from base
    where departement_code is not null
    group by departement_code, departement_nom, carburant, jour
),

final as (
    select
        cast(niveau as string) as niveau,
        cast(territoire_code as string) as territoire_code,
        cast(territoire_nom as string) as territoire_nom,
        cast(carburant as string) as carburant,
        cast(jour as date) as jour,
        cast(nb_stations as bigint) as nb_stations,
        prix_median_eur,
        prix_p10_eur,
        prix_p90_eur,
        cast(prix_p90_eur - prix_p10_eur as decimal(7, 4)) as ecart_p90_p10_eur,
        cast((prix_p90_eur - prix_p10_eur) * 50 as decimal(8, 2)) as ecart_plein_50l_eur,
        nb_stations >= {{ var('territoire_min_stations') }} as est_publiable
    from par_territoire
)

select * from final
