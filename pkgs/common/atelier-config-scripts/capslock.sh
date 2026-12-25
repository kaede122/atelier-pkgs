#!/usr/bin/env bash

if command -v jq >/dev/null 2>&1; then
    if hyprctl devices -j 2>/dev/null | jq -e 'any(.keyboards[]; .capsLock == true)' >/dev/null 2>&1; then
        printf 'CAP'
    fi
elif hyprctl devices -j 2>/dev/null | grep -q '"capsLock": true'; then
    printf 'CAP'
fi
