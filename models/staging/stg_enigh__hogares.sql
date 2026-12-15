with fuente as (

    select * from {{ source('enigh', 'concentradohogar') }}

),

renombrado as (

    select
        folioviv,
        foliohog,
        folioviv || '-' || foliohog as id_hogar,
        factor::integer as factor,
        left(ubica_geo, 2) as entidad,
        tam_loc::integer as tam_localidad,
        est_socio::integer as estrato_socio,
        clase_hog::integer as clase_hogar,
        sexo_jefe::integer as sexo_jefe,
        edad_jefe::integer as edad_jefe,
        educa_jefe::integer as educa_jefe,
        tot_integ::integer as integrantes,
        menores::integer as menores,
        p65mas::integer as personas_65_mas,
        ocupados::integer as ocupados,
        percep_ing::integer as perceptores_ingreso,
        ing_cor::double as ingreso_corriente_trim,
        ingtrab::double as ingreso_trabajo_trim,
        transfer::double as transferencias_trim,
        gasto_mon::double as gasto_monetario_trim

    from fuente

)

select * from renombrado