#!/usr/bin/env bash
set -euo pipefail

if ! command -v trivy >/dev/null 2>&1; then
  echo "error: trivy is required for secret scanning." >&2
  echo "  macOS:   brew install trivy" >&2
  echo "  Windows: winget install AquaSecurity.Trivy" >&2
  exit 1
fi

exec trivy fs \
  --scanners secret \
  --exit-code 1 \
  --quiet \
  --skip-dirs .git,.next,.astro,node_modules,.venv,venv,dist,build \
  --skip-files .env,.env.local,.env.example \
  .
