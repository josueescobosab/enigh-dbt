with hogares as (

    select * from {{ ref('stg_enigh__hogares') }}

),

viviendas as (

    select * from {{ ref('stg_enigh__viviendas') }}

),

personas as (

    select * from {{ ref('int_personas_agregadas_por_hogar') }}

),

unido as (

    select
        h.id_hogar,
        h.folioviv,
        h.factor,
        h.entidad,
        h.tam_localidad,
        h.estrato_socio,
        h.integrantes,
        h.ingreso_corriente_trim,
        h.gasto_monetario_trim,
        p.personas_trabajaron,
        p.personas_hablan_indigena,
        p.edad_promedio,
        v.residentes,
        v.cuartos_dormir,
        v.cuartos_total,
        v.agua_entubada,
        v.drenaje,
        v.tenencia

    from hogares as h
    left join viviendas as v
        on h.folioviv = v.folioviv
    left join personas as p
        on h.id_hogar = p.id_hogar

),

indicadores as (

    select
        *,
        case when tam_localidad = 4 then 'rural' else 'urbano' end as ambito,
        ingreso_corriente_trim / 3 / integrantes as ingreso_pc_mensual,
                -- CONEVAL: razón de personas por cuarto (total de cuartos, no solo dormitorios)
        residentes / nullif(cuartos_total, 0) as personas_por_cuarto

    from unido

),

clasificado as (

    select
        *,
        case
            when ambito = 'rural' and ingreso_pc_mensual < {{ var('lpi_rural') }} then 1
            when ambito = 'urbano' and ingreso_pc_mensual < {{ var('lpi_urbano') }} then 1
            else 0
        end as pobre_ingresos,
        case
            when personas_por_cuarto > {{ var('umbral_hacinamiento') }} then 1
            else 0
        end as hacinamiento

    from indicadores

)

select * from clasificado