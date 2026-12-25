#!/usr/bin/env bash
set -euo pipefail

PKGDIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$PKGDIR"

command -v zstd >/dev/null || { echo "zstd is required to generate oh-my-zsh.tar.zst" >&2; exit 1; }
[[ -d .oh-my-zsh ]] || { echo "Missing .oh-my-zsh source directory in $PKGDIR" >&2; exit 1; }

tmp="$(mktemp "$PKGDIR/.oh-my-zsh.tar.zst.XXXXXX")"
trap 'rm -f -- "$tmp"' EXIT
chmod 0644 "$tmp"
tar --sort=name --mtime=@0 --owner=0 --group=0 --numeric-owner -cf - .oh-my-zsh \
  | zstd -q -19 -T0 -f -o "$tmp"
mv -f -- "$tmp" "$PKGDIR/oh-my-zsh.tar.zst"
trap - EXIT
