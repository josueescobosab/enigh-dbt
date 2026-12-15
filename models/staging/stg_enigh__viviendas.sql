with fuente as (

    select * from {{ source('enigh', 'viviendas') }}

),

renombrado as (

    select
        folioviv,
        left(ubica_geo, 2) as entidad,
        tam_loc::integer as tam_localidad,
        est_socio::integer as estrato_socio,
        factor::integer as factor,
        -- '&' = no especificado en los microdatos del INEGI; se convierte a NULL
        nullif(tipo_viv, '&')::integer as tipo_vivienda,
        nullif(mat_pared, '&')::integer as material_paredes,
        nullif(mat_techos, '&')::integer as material_techos,
        nullif(mat_pisos, '&')::integer as material_pisos,
        nullif(cuart_dorm, '&')::integer as cuartos_dormir,
        nullif(num_cuarto, '&')::integer as cuartos_total,
        nullif(agua_ent, '&')::integer as agua_entubada,
        nullif(excusado, '&')::integer as excusado,
        nullif(drenaje, '&')::integer as drenaje,
        nullif(disp_elect, '&')::integer as electricidad,
        nullif(combus, '&')::integer as combustible_cocina,
        nullif(tenencia, '&')::integer as tenencia,
        tot_resid::integer as residentes,
        tot_hog::integer as hogares_en_vivienda

    from fuente

)

select * from renombrado
   