with personas as (

    select * from {{ ref('stg_enigh__personas') }}

),

agregado as (

    select
        id_hogar,
        count(*) as personas,
        count(*) filter (where edad < 12) as menores_12,
        count(*) filter (where trabajo_mes_pasado = 1) as personas_trabajaron,
        count(*) filter (where habla_indigena = 1) as personas_hablan_indigena,
        round(avg(edad), 1) as edad_promedio,
        max(edad) as edad_maxima

    from personas
    group by id_hogar

)

select * from agregado