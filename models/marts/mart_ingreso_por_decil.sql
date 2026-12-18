with hogares as (

    select
        id_hogar,
        factor,
        ingreso_pc_mensual,
        ingreso_corriente_trim,
        pobre_ingresos
    from {{ ref('int_hogares_enriquecidos') }}

),

acumulado as (

    select
        *,
        sum(factor) over (
            order by ingreso_pc_mensual, id_hogar
            rows between unbounded preceding and current row
        ) as factor_acumulado,
        sum(factor) over () as factor_total

    from hogares

),

con_decil as (

    select
        *,
        least(ceil(10 * factor_acumulado / factor_total), 10)::integer as decil

    from acumulado

),

por_decil as (

    select
        decil,
        count(*) as hogares_muestra,
        sum(factor) as hogares_estimados,
        round(min(ingreso_pc_mensual), 2) as ingreso_pc_min,
        round(max(ingreso_pc_mensual), 2) as ingreso_pc_max,
        round(sum(factor * ingreso_pc_mensual) / sum(factor), 2) as ingreso_pc_promedio,
        round(100 * sum(factor * pobre_ingresos) / sum(factor), 1) as pct_pobreza,
        sum(factor * ingreso_corriente_trim) as ingreso_total

    from con_decil
    group by decil

),

final as (

    select
        *,
        round(100 * ingreso_total / sum(ingreso_total) over (), 1) as pct_ingreso_nacional,
        round(ingreso_pc_promedio / lag(ingreso_pc_promedio) over (order by decil), 2) as veces_decil_anterior

    from por_decil

)

select * from final