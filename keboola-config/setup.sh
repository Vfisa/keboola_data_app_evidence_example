#!/bin/bash
set -Eeuo pipefail

cd /app

echo "=== Installing Node.js dependencies ==="
npm install

echo "=== Copying Keboola Input Mapping CSVs into Evidence sources ==="
mkdir -p /app/sources/keboola/
if [ -d /data/in/tables ] && [ "$(ls -A /data/in/tables/*.csv 2>/dev/null)" ]; then
    cp /data/in/tables/*.csv /app/sources/keboola/
    echo "Copied CSV files:"
    ls -la /app/sources/keboola/
else
    echo "Warning: No CSV files found in /data/in/tables/"
    echo "Make sure Input Mapping is configured in the Data App settings."
fi

echo "=== Running Evidence sources (fetching data) ==="
npm run sources

echo "=== Building Evidence static site ==="
npm run build

echo "=== Build complete. Static files in /app/build/ ==="
ls -la /app/build/ || echo "Warning: build directory not found"
