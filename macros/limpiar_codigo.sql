{% macro limpiar_codigo(columna) %}
    nullif(nullif(trim({{ columna }}), ''), '&')::integer
{% endmacro %}