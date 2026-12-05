#!/bin/bash
set -Eeuo pipefail

# Started by supervisord when the app runs, so the variables Keboola injects
# (STORAGE_API_TOKEN_PATH, KBC_URL, WORKSPACE_ID, ...) are available here.
# Picks the report for the project's backend: /app/bigquery or /app/snowflake.
# The secret EVIDENCE_PROJECT overrides the detection.
project="${EVIDENCE_PROJECT:-}"
if [ -z "$project" ]; then
  token=""
  if [ -n "${STORAGE_API_TOKEN_PATH:-}" ] && [ -r "$STORAGE_API_TOKEN_PATH" ]; then
    token="$(tr -d '[:space:]' < "$STORAGE_API_TOKEN_PATH")"
  fi
  token="${token:-${KBC_TOKEN:-}}"
  if [ -n "$token" ] && [ -n "${KBC_URL:-}" ]; then
    project="$(curl -fsS -H "X-StorageApi-Token: $token" "${KBC_URL%/}/v2/storage/tokens/verify" \
      | grep -o '"defaultBackend" *: *"[a-z]*"' | head -n 1 | sed 's/.*"\([a-z]*\)"$/\1/')" || true
  fi
fi
if [ -z "$project" ] || [ ! -f "/app/$project/connection.yaml" ]; then
  echo "Couldn't pick a report for backend '${project}'. Turn on Storage Access, or set" >&2
  echo "EVIDENCE_PROJECT to 'bigquery' or 'snowflake' in the data app's secrets." >&2
  exit 1
fi

echo "Serving the $project report (/app/$project)"
exec /app/.bin/evidence serve --project "/app/$project" --host 127.0.0.1 --port 3000 --no-open
