with territoires as (
    select * from {{ ref('mart_prix_territoire_jour') }}
),
france as (
    select carburant, jour, nb_stations as n_france
    from territoires
    where niveau = 'france'
),
departements as (
    select carburant, jour, sum(nb_stations) as n_departements
    from territoires
    where niveau = 'departement'
    group by carburant, jour
),
regions as (
    select carburant, jour, sum(nb_stations) as n_regions
    from territoires
    where niveau = 'region'
    group by carburant, jour
)
select
    coalesce(f.carburant, d.carburant, r.carburant) as carburant,
    coalesce(f.jour, d.jour, r.jour) as jour,
    f.n_france,
    d.n_departements,
    r.n_regions
from france as f
full outer join departements as d
    on f.carburant = d.carburant and f.jour = d.jour
full outer join regions as r
    on coalesce(f.carburant, d.carburant) = r.carburant
    and coalesce(f.jour, d.jour) = r.jour
where f.n_france is null
    or d.n_departements is null
    or r.n_regions is null
    or f.n_france <> d.n_departements
    or f.n_france <> r.n_regions
