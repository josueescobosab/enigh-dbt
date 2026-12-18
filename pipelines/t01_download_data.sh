#!/usr/bin/env bash
set -e

BASE="https://www.inegi.org.mx/contenidos/programas/enigh/nc/2024/microdatos"
TABLAS="concentradohogar viviendas poblacion"

mkdir -p data/raw data/db

for tabla in $TABLAS; do
    echo "Descargando $tabla..."
    curl -fL --retry 3 "$BASE/enigh2024_ns_${tabla}_csv.zip" -o "data/raw/$tabla.zip"
    unzip -o "data/raw/$tabla.zip" -d data/raw
    rm "data/raw/$tabla.zip"
done

echo "Datos descargados:"
ls -lh data/raw