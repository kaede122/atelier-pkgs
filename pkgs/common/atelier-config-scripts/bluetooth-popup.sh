#!/usr/bin/env bash

set -euo pipefail

app="blueman-manager"
class="blueman-manager"
width=600
height=500
right_margin=610
top=40

find_addr() {
    hyprctl clients -j |
        jq -r --arg class "$class" '.[] | select(.class == $class and .mapped == true) | .address' |
        tail -n1
}

addr="$(find_addr)"
if [[ -z "$addr" ]]; then
    # The exec rule floats the new window right away. The shaping loop below
    # still reapplies geometry after the client is mapped, because some apps
    # (Bluetooth Manager, Network Connections) map after the rule is evaluated.
    hyprctl dispatch "hl.dsp.exec_cmd(\"$app\", { float = true, size = { \"$width\", \"$height\" }, move = { \"monitor_w-$right_margin\", \"$top\" } })" >/dev/null

    for _ in {1..50}; do
        addr="$(find_addr)"
        [[ -n "$addr" ]] && break
        sleep 0.1
    done
fi

[[ -n "$addr" ]] || exit 0

monitor_width="$(
    hyprctl monitors -j |
        jq -r '.[] | select(.focused) | .width' |
        head -n1
)"
x=$((monitor_width - right_margin))

# Hyprland 0.57 Lua float accepts toggle/enable/disable (not set/unset).
# Reapply until the mapped client reports the requested floating geometry.
for _ in {1..10}; do
    hyprctl dispatch "hl.dsp.window.float({ action = \"enable\", window = \"address:$addr\" })" >/dev/null
    hyprctl dispatch "hl.dsp.window.resize({ x = $width, y = $height, window = \"address:$addr\" })" >/dev/null
    hyprctl dispatch "hl.dsp.window.move({ x = $x, y = $top, window = \"address:$addr\" })" >/dev/null
    hyprctl dispatch "hl.dsp.focus({ window = \"address:$addr\" })" >/dev/null

    state="$(
        hyprctl clients -j |
            jq -r --arg addr "$addr" '.[] | select(.address == $addr) | "\(.floating) \(.size[0]) \(.size[1]) \(.at[0]) \(.at[1])"'
    )"
    if [[ "$state" == "true $width $height $x $top" ]]; then
        exit 0
    fi
    sleep 0.15
done
