-- Cada decil debe tener aproximadamente el 10% de los hogares del país.
-- Falla si algún decil se aleja más de 0.5 puntos porcentuales del 10%.

with deciles as (

    select
        decil,
        hogares_estimados,
        sum(hogares_estimados) over () as total_hogares

    from {{ ref('mart_ingreso_por_decil') }}

)

select *
from deciles
where abs(100.0 * hogares_estimados / total_hogares - 10) > 0.5