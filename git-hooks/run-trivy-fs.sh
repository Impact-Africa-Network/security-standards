#!/usr/bin/env bash
set -euo pipefail

if ! command -v trivy >/dev/null 2>&1; then
  echo "error: trivy is required before pushing." >&2
  echo "  macOS:   brew install trivy" >&2
  echo "  Windows: winget install AquaSecurity.Trivy" >&2
  exit 1
fi

exec trivy fs \
  --scanners vuln,misconfig \
  --severity HIGH,CRITICAL \
  --ignore-unfixed \
  --exit-code 1 \
  --quiet \
  --skip-dirs .git,.next,.astro,node_modules,.venv,venv,dist,build \
  .
