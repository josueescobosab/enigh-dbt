with hogares as (

    select * from {{ ref('int_hogares_enriquecidos') }}

),

entidades as (

    select * from {{ ref('entidades') }}

),

por_entidad as (

    select
        entidad,
        count(*) as hogares_muestra,
        sum(factor) as hogares_estimados,
        sum(factor * pobre_ingresos) as hogares_pobres_estimados,
        sum(factor * hacinamiento) as hogares_hacinamiento_estimados,
        round(sum(factor * ingreso_pc_mensual) / sum(factor), 2) as ingreso_pc_promedio

    from hogares
    group by entidad

),

con_tasas as (

    select
        *,
        round(100 * hogares_pobres_estimados / hogares_estimados, 1) as pct_pobreza,
        round(100 * hogares_hacinamiento_estimados / hogares_estimados, 1) as pct_hacinamiento

    from por_entidad

),

con_ventanas as (

    select
        e.nombre_entidad,
        c.*,
        rank() over (order by c.pct_pobreza desc) as ranking_pobreza,
        round(100 * c.hogares_pobres_estimados / sum(c.hogares_pobres_estimados) over (), 1) as pct_del_total_nacional,
        round(c.pct_pobreza - 100 * sum(c.hogares_pobres_estimados) over () / sum(c.hogares_estimados) over (), 1) as diferencia_vs_nacional

    from con_tasas as c
    left join entidades as e
        on c.entidad = e.entidad

)

select * from con_ventanas