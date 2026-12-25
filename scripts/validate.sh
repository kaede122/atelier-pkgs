#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
errors=0

printf 'Validating Atelier package tree: %s\n' "$ROOT"

while IFS= read -r -d '' file; do
    printf 'Checking %s\n' "${file#"$ROOT"/}"
    if ! bash -n "$file"; then
        errors=$((errors + 1))
    fi
    if command -v makepkg >/dev/null 2>&1; then
        if ! (cd "$(dirname "$file")" && makepkg --printsrcinfo >/dev/null); then
            printf '  ERROR: makepkg --printsrcinfo failed\n' >&2
            errors=$((errors + 1))
        fi
    fi
done < <(find "$ROOT/pkgs" -type f -name PKGBUILD -print0 2>/dev/null)

# Validate shell scripts too, including package source preparation hooks.
while IFS= read -r -d '' file; do
    printf 'Checking shell script %s\n' "${file#"$ROOT"/}"
    bash -n "$file" || errors=$((errors + 1))
done < <(
    find "$ROOT/scripts" -type f -name '*.sh' ! -name validate.sh -print0
    find "$ROOT/pkgs" -type f \( -name 'prepare-source.sh' -o -name '*.install' \) -print0
)

# Validate helper Python scripts without writing __pycache__ files.
if command -v python3 >/dev/null 2>&1; then
    while IFS= read -r -d '' file; do
        printf 'Checking python script %s\n' "${file#"$ROOT"/}"
        python3 -c 'import ast, sys; ast.parse(open(sys.argv[1], encoding="utf-8").read(), sys.argv[1])' "$file" \
            || errors=$((errors + 1))
    done < <(find "$ROOT/scripts" -type f -name '*.py' -print0)
fi

if (( errors > 0 )); then
    printf 'Validation failed: %d issue(s).\n' "$errors" >&2
    exit 1
fi

printf 'Validation passed. Note: syntax validation is not a substitute for a real package build/test.\n'
