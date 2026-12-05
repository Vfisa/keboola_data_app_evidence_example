#!/bin/bash
set -Eeuo pipefail

# 1. Download the Evidence binary.
#    By default: the preview build of Evidence with the Keboola connector.
#    Optional secrets: EVIDENCE_VERSION (an Evidence release that includes the
#    connector) or EVIDENCE_BINARY_URL (a Linux build of your own).
DEFAULT_BINARY_URL="https://github.com/Vfisa/evidence/releases/download/keboola-connector-preview.2/evidence-linux-x64"
case "$(uname -m)" in
  x86_64) target=linux-x64 ;;
  aarch64 | arm64) target=linux-arm64 ;;
  *) echo "unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac
if [ -n "${EVIDENCE_VERSION:-}" ] && [ -z "${EVIDENCE_BINARY_URL:-}" ]; then
  url="https://gaamozau3jchzs3r.public.blob.vercel-storage.com/cli/v${EVIDENCE_VERSION}/evidence-${target}"
else
  # A URL ending in evidence-linux-x64 is switched to the container's architecture.
  url="${EVIDENCE_BINARY_URL:-$DEFAULT_BINARY_URL}"
  url="${url/evidence-linux-x64/evidence-${target}}"
fi

mkdir -p /app/.bin
echo "Downloading Evidence from $url"
curl -fsSL "$url" -o /app/.bin/evidence
chmod +x /app/.bin/evidence
/app/.bin/evidence --version

# 2. Pick the report for the project's backend: /app/bigquery or /app/snowflake.
#    EVIDENCE_PROJECT overrides the detection.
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
if [ ! -d "/app/$project" ] || [ ! -f "/app/$project/connection.yaml" ]; then
  echo "Couldn't pick a report for backend '${project}'. Turn on Storage Access, or set" >&2
  echo "EVIDENCE_PROJECT to 'bigquery' or 'snowflake' in the data app's secrets." >&2
  exit 1
fi
ln -sfn "/app/$project" /app/project
echo "Serving the $project report (/app/$project)"
