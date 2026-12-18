# Imagen base: Linux mínimo con Python 3.13
FROM python:3.13-slim

# Herramientas que usa el pipeline de descarga
RUN apt-get update \
    && apt-get install -y --no-install-recommends curl unzip \
    && rm -rf /var/lib/apt/lists/*

# Instalar uv copiándolo de su imagen oficial
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /bin/

WORKDIR /app

# Primero las dependencias, para aprovechar la caché de Docker
COPY pyproject.toml uv.lock .python-version ./
RUN uv sync --locked

# Después el resto del proyecto
COPY . .

ENV DB=/app/data/db/enigh.duckdb

# Al ejecutar el contenedor: descargar los datos y construir el proyecto
CMD ["bash", "-c", "bash pipelines/t01_download_data.sh && uv run dbt build"]
