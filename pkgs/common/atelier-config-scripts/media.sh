#!/bin/bash

# Waybar media module for Atelier/Nuroneko.
# - picks the active MPRIS player (MPD first when playing)
# - emits JSON safely (titles may contain quotes or backslashes)
# - control subcommands: media.sh play-pause|next|previous

MAX_LEN=20
SPEED=0.3

emit() {
  jq -cn --arg text "$1" --arg class "$2" --arg tooltip "$3" \
    '{text:$text, class:$class, tooltip:$tooltip}'
}

bus_available() {
  case "${DBUS_SESSION_BUS_ADDRESS:-}" in
    ""|"disabled:") ;;
    *) return 0 ;;
  esac
  [ -S "${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/bus" ]
}

pick_player() {
  local names name status want pref

  names=$(playerctl -l 2>/dev/null) || return 1
  [ -n "$names" ] || return 1

  # Prefer a playing player, then a paused one. Within the same state,
  # prefer MPD over browsers so ncmpcpp/MPD wins when it is active.
  for want in Playing Paused; do
    for pref in mpd firefox chromium spotify; do
      for name in $names; do
        case "$name" in
          "$pref"|"$pref".instance_*)
            status=$(playerctl -p "$name" status 2>/dev/null)
            if [ "$status" = "$want" ]; then
              printf '%s\n' "$name"
              return 0
            fi
            ;;
        esac
      done
    done

    for name in $names; do
      status=$(playerctl -p "$name" status 2>/dev/null)
      if [ "$status" = "$want" ]; then
        printf '%s\n' "$name"
        return 0
      fi
    done
  done

  printf '%s\n' "$names" | head -n1
}

scroll_text() {
  local text="$1"
  local len=${#text}
  local padded_len
  local i
  local slice
  local remainder
  local check_player
  local check_status
  local check_title
  local check_artist

  text="$text   "
  padded_len=${#text}

  if [ "$len" -le "$MAX_LEN" ]; then
    emit "$icon $1" "normal" "$full_metadata"
    sleep 1
    return
  fi

  for ((i = 0; i < padded_len; i++)); do
    # Re-check the active player/status/title periodically so a long title
    # does not pin the module to a stale player.
    if [ $((i % 8)) -eq 0 ] && [ "$i" -gt 0 ]; then
      check_player=$(pick_player 2>/dev/null) || return 0
      [ "$check_player" = "$player" ] || return 0
      check_status=$(playerctl -p "$player" status 2>/dev/null)
      [ "$check_status" = "Playing" ] || return 0
      check_title=$(playerctl -p "$player" metadata title 2>/dev/null)
      check_title=${check_title//$'\n'/ }
      [ "$check_title" = "${title:-}" ] || return 0
      check_artist=$(playerctl -p "$player" metadata artist 2>/dev/null)
      check_artist=${check_artist//$'\n'/ }
      [ "$check_artist" = "${artist:-}" ] || return 0
    fi

    slice="${text:$i:$MAX_LEN}"

    if [ ${#slice} -lt "$MAX_LEN" ]; then
      remainder=$((MAX_LEN - ${#slice}))
      slice="${slice}${text:0:$remainder}"
    fi

    emit "$icon $slice" "normal" "$full_metadata"
    sleep "$SPEED"
  done
}

# Control subcommands used by Waybar on-click / on-scroll.
if [ "$#" -gt 0 ]; then
  player=$(pick_player) || exit 0
  [ -n "$player" ] || exit 0
  case "$1" in
    play-pause) exec playerctl -p "$player" play-pause ;;
    next)       exec playerctl -p "$player" next ;;
    previous)   exec playerctl -p "$player" previous ;;
    *)
      printf 'usage: %s [play-pause|next|previous]\n' "$0" >&2
      exit 2
      ;;
  esac
fi

while true; do
  player=$(pick_player) || player=""

  if [ -z "$player" ]; then
    if bus_available; then
      emit "󰝛 No Media" "muted" "No media playing"
    else
      emit "󰝛 No Media" "muted" "D-Bus session bus tidak tersedia"
    fi
    sleep 2
    continue
  fi

  status=$(playerctl -p "$player" status 2>/dev/null)
  case "$status" in
    Playing|Paused) ;;
    *)
      emit "󰝛 No Media" "muted" "No media playing"
      sleep 2
      continue
      ;;
  esac

  artist=$(playerctl -p "$player" metadata artist 2>/dev/null)
  title=$(playerctl -p "$player" metadata title 2>/dev/null)
  artist=${artist//$'\n'/ }
  title=${title//$'\n'/ }

  if [ -n "$artist" ] && [ -n "$title" ]; then
    display_text="$artist - $title"
  elif [ -n "$title" ]; then
    display_text="$title"
  else
    display_text="Unknown Source"
  fi

  full_metadata=$(printf 'Artist: %s\nTitle: %s\nPlayer: %s' \
    "${artist:-Unknown}" "${title:-Unknown}" "$player")

  if [ "$status" = "Playing" ]; then
    icon="󰏤"
    scroll_text "$display_text"
  else
    icon="󰐊"
    emit "$icon ${display_text:0:$MAX_LEN}" "paused" "$full_metadata (Paused)"
    sleep 1
  fi
done
