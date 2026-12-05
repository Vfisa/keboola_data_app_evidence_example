#!/bin/bash
set -Eeuo pipefail

# Runs while Keboola builds the app image: the data app's runtime variables
# (Storage token, workspace, secrets) aren't available yet. Only download Evidence.
# By default: the preview build of Evidence with the Keboola connector.
# Optional secrets (read only if the platform passes them to the build):
# EVIDENCE_VERSION (an Evidence release that includes the connector) or
# EVIDENCE_BINARY_URL (a Linux build of your own).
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
