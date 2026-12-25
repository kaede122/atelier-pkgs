#!/bin/bash
# Atelier wrapper for running the packaged Buildroot source tree.
set -euo pipefail

SRC_DIR="/usr/share/buildroot"

usage() {
  cat <<'EOF'
Usage: buildroot [make arguments...]

Run Buildroot from the packaged source tree (/usr/share/buildroot).

Output directory selection:
  O=/path/to/output        Passed through as Buildroot's O= directory
                           (relative paths are resolved against the current directory).
  BUILDROOT_OUTPUT=/path   Used when O= is not given.
  default                  $PWD/output
  BR2_DL_DIR               Download cache; defaults to $out/dl (never the read-only
                           /usr/share/buildroot tree).

All other arguments are passed to make in /usr/share/buildroot.
Examples:
  buildroot menuconfig
  buildroot
  buildroot O=/srv/buildroot-output my_defconfig
  buildroot help
EOF
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  usage
  exit 0
fi

if [[ ! -d "$SRC_DIR" ]]; then
  echo "buildroot: source tree not found: $SRC_DIR" >&2
  exit 1
fi

out=""
declare -a args=()
for arg in "$@"; do
  if [[ "$arg" == O=* ]]; then
    out="${arg#O=}"
  else
    args+=("$arg")
  fi
done

if [[ -z "$out" ]]; then
  out="${BUILDROOT_OUTPUT:-$PWD/output}"
fi

out="$(realpath -m -- "$out")"
if [[ "$out" == *"@"* ]]; then
  echo "buildroot: output directory must not contain '@': $out" >&2
  exit 1
fi

umask 0022
mkdir -p -- "$out"

# Buildroot's default DL_DIR is $(TOPDIR)/dl (the read-only packaged source
# tree). Keep downloads inside the output tree unless the caller overrides it.
if [[ -z "${BR2_DL_DIR:-}" ]]; then
  export BR2_DL_DIR="$out/dl"
fi

exec make -C "$SRC_DIR" O="$out" ${args[@]+"${args[@]}"}
