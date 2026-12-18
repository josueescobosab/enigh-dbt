# Modelado de datos de la ENIGH 2024 con dbt y DuckDB

![CI](https://github.com/josueescobosab/enigh-dbt/actions/workflows/ci.yml/badge.svg?event=pull_request) 
📖 **[Documentación del proyecto (dbt docs)](https://josueescobosab.github.io/enigh-dbt/)**: modelos, columnas, tests y linaje.

Proyecto de analytics engineering que transforma los microdatos de la Encuesta Nacional de Ingresos y Gastos de los Hogares (ENIGH) 2024 del INEGI en tablas limpias, probadas y documentadas, usando **dbt** sobre **DuckDB**.

## Linaje

![Linaje del proyecto](docs/linaje.png)

Tres fuentes (concentradohogar, viviendas y poblacion) pasan por tres capas:

| Capa | Materialización | Qué hace |
|---|---|---|
| **staging** | view | Limpia cada fuente: renombra, tipa, crea llaves y convierte valores no especificados (`&`) y no aplicables (espacios) a NULL |
| **intermediate** | view | Resume personas por hogar y une hogares, viviendas y personas; calcula ingreso per cápita, pobreza por ingresos y hacinamiento |
| **marts** | table | Tablas finales: pobreza por entidad y deciles de ingreso |

## Técnicas utilizadas

- **CTEs** en todos los modelos, con el patrón importar → transformar → seleccionar.
- **Window functions**: `rank()`, `sum() over ()`, suma acumulada con marco de ventana (`rows between unbounded preceding and current row`) y `lag()`.
- **Tests de datos**: 28 tests, entre ellos `unique`, `not_null`, `accepted_values`, `relationships` y un test personalizado que valida que cada decil tenga ~10% de los hogares.
- **Macro** `limpiar_codigo` para estandarizar valores faltantes.
- **Seed** con el catálogo de entidades federativas.
- **Variables** de dbt para las líneas de pobreza de CONEVAL y el umbral de hacinamiento.
- **CI con GitHub Actions**: cada pull request descarga los datos y corre `dbt build`; la rama `main` está protegida y solo acepta cambios con el check en verde.

## Resultados principales

- **26.8%** de los hogares del país está en pobreza por ingresos (líneas de CONEVAL, agosto 2024).
- **Chiapas** tiene la mayor tasa (59.9%), pero el **Estado de México** concentra la mayor parte de los hogares pobres del país (13.6%): la tasa y el volumen llevan a prioridades distintas.
- El **decil 10** recibe el **25.2%** del ingreso corriente nacional; el **decil 1**, el **3.3%**.

## Decisiones metodológicas

- **Hacinamiento:** más de 2.5 personas por cuarto, usando el **total de cuartos** de la vivienda, según la metodología de CONEVAL. Con solo cuartos para dormir, el indicador subía de 3.0% a 15.1% de los hogares.
- **Deciles:** por ingreso corriente mensual **per cápita**, ponderados con el factor de expansión. INEGI publica deciles por ingreso total del hogar, así que las cifras no son directamente comparables con las oficiales.
- **Validación:** el porcentaje de pobreza coincide con el calculado en [pobreza-ml-enigh](https://github.com/josueescobosab/pobreza-ml-enigh) con un pipeline independiente.

## Estructura

```
├── pipelines/      # descarga de los microdatos
├── models/
│   ├── staging/    # una vista limpia por fuente
│   ├── intermediate/
│   └── marts/      # tablas finales
├── macros/         # limpiar_codigo
├── seeds/          # catálogo de entidades
├── tests/          # tests personalizados
└── docs/           # imágenes del README
```

## Cómo reproducirlo

### Con uv

Requisitos: [uv](https://docs.astral.sh/uv/), [direnv](https://direnv.net/), `curl` y `unzip`.

```bash
git clone https://github.com/josueescobosab/enigh-dbt.git
cd enigh-dbt
uv sync --locked                      # instala dbt-duckdb y dependencias
direnv allow                          # define la variable DB y activa el entorno
bash pipelines/t01_download_data.sh   # descarga las 3 tablas de la ENIGH 2024
uv run dbt build                      # construye y prueba todo el proyecto
uv run dbt docs generate              # genera la documentación
uv run dbt docs serve --port 8080     # la abre en http://localhost:8080
```

### Con Docker

Sin instalar Python, uv ni dbt; solo [Docker](https://www.docker.com/):

```bash
git clone https://github.com/josueescobosab/enigh-dbt.git
cd enigh-dbt
docker build -t enigh-dbt .
docker run --rm enigh-dbt
```

## Limitaciones

- La pobreza se mide solo por ingresos y de forma simplificada; no equivale a la medición multidimensional oficial.
- Los porcentajes son de hogares, no de personas.

## Siguientes pasos

- Ejecutar el mismo proyecto en un data warehouse en la nube.

## Autor

Josué Escobosa · Maestría en Ciencia de Datos y Políticas Públicas, Tecnológico de Monterrey · [LinkedIn](https://www.linkedin.com/in/josue-escobosa-50967a283)