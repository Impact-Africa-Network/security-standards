#!/usr/bin/env bash
set -euo pipefail

if ! command -v semgrep >/dev/null 2>&1; then
  echo "error: semgrep is required before pushing." >&2
  echo "  macOS:   brew install semgrep" >&2
  echo "  Windows: pip install semgrep" >&2
  exit 1
fi

resolve_base_ref() {
  if git rev-parse --verify --quiet '@{u}' >/dev/null 2>&1; then
    echo '@{u}'
  elif git rev-parse --verify --quiet origin/main >/dev/null 2>&1; then
    echo origin/main
  elif git rev-parse --verify --quiet origin/master >/dev/null 2>&1; then
    echo origin/master
  elif git rev-parse --verify --quiet HEAD~1 >/dev/null 2>&1; then
    echo HEAD~1
  else
    echo ""
  fi
}

base_ref="$(resolve_base_ref)"
changed_files=()

if [[ -n "${base_ref}" ]]; then
  while IFS= read -r file_path; do
    [[ -f "${file_path}" ]] && changed_files+=("${file_path}")
  done < <(git diff --name-only --diff-filter=ACM "${base_ref}...HEAD")
else
  while IFS= read -r file_path; do
    [[ -f "${file_path}" ]] && changed_files+=("${file_path}")
  done < <(git ls-files)
fi

if (( ${#changed_files[@]} == 0 )); then
  exit 0
fi

config_args=(--config p/default --config p/owasp-top-ten --config p/secrets)
if [[ -d .semgrep ]]; then
  config_args+=(--config .semgrep/)
fi

exec semgrep scan "${config_args[@]}" --error --metrics=off --quiet -- "${changed_files[@]}"
