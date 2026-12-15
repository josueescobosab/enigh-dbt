with fuente as (

    select * from {{ source('enigh', 'poblacion') }}

),

renombrado as (

    select
        folioviv,
        foliohog,
        numren,
        folioviv || '-' || foliohog as id_hogar,
        folioviv || '-' || foliohog || '-' || numren as id_persona,
        -- limpiar_codigo: ' ' (no aplica) y '&' (no especificado) se convierten a NULL
        {{ limpiar_codigo('parentesco') }} as parentesco,
        {{ limpiar_codigo('sexo') }} as sexo,
        {{ limpiar_codigo('edad') }} as edad,
        {{ limpiar_codigo('edo_conyug') }} as estado_conyugal,
        {{ limpiar_codigo('hablaind') }} as habla_indigena,
        {{ limpiar_codigo('alfabetism') }} as alfabetismo,
        {{ limpiar_codigo('asis_esc') }} as asiste_escuela,
        {{ limpiar_codigo('nivelaprob') }} as nivel_aprobado,
        {{ limpiar_codigo('gradoaprob') }} as grado_aprobado,
        {{ limpiar_codigo('trabajo_mp') }} as trabajo_mes_pasado

    from fuente

)

select * from renombrado