# security-standards

Shared Git hooks (`pre-commit` + `pre-push`) and GitHub Actions reusable workflow for **Trivy** (secrets, SCA, misconfig) and **Semgrep** (SAST) across Impact Africa Network repositories.

## Local hooks (`.pre-commit-config.yaml`)

```yaml
default_install_hook_types: [pre-commit, pre-push]

repos:
  - repo: https://github.com/Impact-Africa-Network/security-standards.git
    rev: v1.0.0
    hooks:
      - id: trivy-secrets
      - id: semgrep-sast
      - id: trivy-vuln-misconfig
```

Install locally:

```bash
brew install pre-commit semgrep trivy
pre-commit install
```

## PR gate (`.github/workflows/security.yml`)

```yaml
name: Security (Trivy + Semgrep)

on:
  pull_request:
  push:
    branches: [main, master]
  schedule:
    - cron: "0 6 * * 1"

jobs:
  security:
    uses: Impact-Africa-Network/security-standards/.github/workflows/security.yml@v1
    permissions:
      contents: read
      security-events: write
```
