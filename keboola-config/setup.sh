#!/bin/bash
set -Eeuo pipefail

# Set EVIDENCE_VERSION to a release that includes the Keboola connector,
# or EVIDENCE_BINARY_URL to a Linux build of your own.
case "$(uname -m)" in
  x86_64) target=linux-x64 ;;
  aarch64 | arm64) target=linux-arm64 ;;
  *) echo "unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac
if [ -n "${EVIDENCE_BINARY_URL:-}" ]; then
  url="$EVIDENCE_BINARY_URL"
elif [ -n "${EVIDENCE_VERSION:-}" ]; then
  url="https://gaamozau3jchzs3r.public.blob.vercel-storage.com/cli/v${EVIDENCE_VERSION}/evidence-${target}"
else
  echo "Set EVIDENCE_VERSION or EVIDENCE_BINARY_URL in the data app's secrets." >&2
  exit 1
fi

mkdir -p /app/.bin
curl -fsSL "$url" -o /app/.bin/evidence
chmod +x /app/.bin/evidence
/app/.bin/evidence --version
