#!/bin/bash
# Atelier wrapper for FirmAE. Keeps the packaged tree in /opt/firmae immutable
# and runs upstream tools from a writable state directory.
set -euo pipefail

SRC_DIR="/opt/firmae"
VERSION="1.0"

usage() {
  cat <<'EOF'
Usage:
  sudo firmae -ec <brand> <firmware>    Docker mode: check emulation only
  sudo firmae -ea <brand> <firmware>    Docker mode: check + analyze
  sudo firmae -r <brand> <firmware>     Native mode: run emulation
  sudo firmae -c <brand> <firmware>     Native mode: check only
  sudo firmae -a <brand> <firmware>     Native mode: analyze
  sudo firmae -d <brand> <firmware>     Native mode: debug

  sudo firmae --docker-init             Build the fcore Docker image from ./core
  sudo firmae --fetch-binaries          Download native-mode binaries with download.sh
  sudo firmae --reset-state             Remove the writable state directory
  firmae --help | --version

Environment:
  FIRMAE_STATE_DIR   Writable state directory (default: /var/lib/firmae)

Docker mode (-ec/-ea) requires a running Docker daemon and an fcore image
created with "sudo firmae --docker-init". Native mode requires PostgreSQL,
QEMU and downloaded binaries as described in the package README.
EOF
}

die() {
  echo "firmae: $*" >&2
  exit 1
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  usage
  exit 0
fi

if [[ "${1:-}" == "--version" ]]; then
  echo "firmae ${VERSION}"
  exit 0
fi

if [[ $# -lt 1 ]]; then
  usage >&2
  exit 1
fi

[[ "$(id -u)" -eq 0 ]] || die "must be run as root (use sudo)"
[[ -d "$SRC_DIR" ]] || die "source tree not found: $SRC_DIR"

STATE_DIR="${FIRMAE_STATE_DIR:-/var/lib/firmae}"

init_state() {
  mkdir -p -- "$STATE_DIR"
  local marker="$STATE_DIR/.atelier-src-version"
  if [[ ! -f "$marker" ]] || [[ "$(cat "$marker")" != "$VERSION" ]]; then
    cp -a "$SRC_DIR/." "$STATE_DIR/"
    printf '%s\n' "$VERSION" > "$marker"
  fi
  mkdir -p -- "$STATE_DIR/scratch" "$STATE_DIR/images" "$STATE_DIR/binaries"
}

case "$1" in
  --reset-state)
    [[ $# -eq 1 ]] || die "--reset-state takes no arguments"
    rm -rf -- "$STATE_DIR"
    echo "firmae: removed state directory $STATE_DIR"
    exit 0
    ;;
  --docker-init)
    [[ $# -eq 1 ]] || die "--docker-init takes no arguments"
    init_state
    cd "$STATE_DIR"
    exec ./docker-init.sh
    ;;
  --fetch-binaries)
    [[ $# -eq 1 ]] || die "--fetch-binaries takes no arguments"
    init_state
    cd "$STATE_DIR"
    exec ./download.sh
    ;;
  -ec|-ea)
    [[ $# -eq 3 ]] || { usage >&2; exit 1; }
    brand="$2"
    firmware_arg="$3"
    firmware="$(realpath -m -- "$firmware_arg")"
    [[ -e "$firmware" ]] || die "firmware path not found: $firmware_arg"
    init_state
    cd "$STATE_DIR"
    exec python3 ./docker-helper.py "$1" "$brand" "$firmware"
    ;;
  -r|-c|-a|-d|--run|--check|--analyze|--debug)
    [[ $# -eq 3 ]] || { usage >&2; exit 1; }
    brand="$2"
    firmware_arg="$3"
    firmware="$(realpath -m -- "$firmware_arg")"
    [[ -e "$firmware" ]] || die "firmware path not found: $firmware_arg"
    init_state
    cd "$STATE_DIR"
    exec ./run.sh "$1" "$brand" "$firmware"
    ;;
  *)
    usage >&2
    exit 1
    ;;
esac
