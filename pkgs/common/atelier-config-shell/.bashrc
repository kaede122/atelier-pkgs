# Atelier Fastfetch and Neofetch routing.
# Kitty and Ghostty use their terminal-specific profiles (and welcome cards).
# Other terminals and Linux virtual consoles use the portable ASCII profile with
# Fastfetch's built-in Artix logo.
atelier_fastfetch_terminal() {
  # Prefer explicit emulator environment markers. They remain reliable even
  # when TERM is overridden by the user's terminal configuration.
  if [[ -n "${KITTY_WINDOW_ID:-}" ]]; then
    printf '%s\n' kitty
  elif [[ -n "${GHOSTTY_RESOURCES_DIR:-}" ]]; then
    printf '%s\n' ghostty
  else
    case "${TERM:-}" in
      xterm-kitty)   printf '%s\n' kitty ;;
      xterm-ghostty) printf '%s\n' ghostty ;;
      *)             printf '%s\n' other ;;
    esac
  fi
}

atelier_fastfetch_profile() {
  local dir="${XDG_CONFIG_HOME:-$HOME/.config}/fastfetch"

  case "$(atelier_fastfetch_terminal)" in
    kitty)   printf '%s\n' "$dir/config-kitty.jsonc" ;;
    ghostty) printf '%s\n' "$dir/config-ghostty.jsonc" ;;
    *)       printf '%s\n' "$dir/config-ascii.jsonc" ;;
  esac
}

# The first shell display is the compact welcome card on Kitty/Ghostty.
# Other terminals and Linux virtual consoles use config-ascii.jsonc.
atelier_fastfetch_welcome_profile() {
  local dir="${XDG_CONFIG_HOME:-$HOME/.config}/fastfetch"

  case "$(atelier_fastfetch_terminal)" in
    kitty)   printf '%s\n' "$dir/welcome-kitty.jsonc" ;;
    ghostty) printf '%s\n' "$dir/welcome-ghostty.jsonc" ;;
    *)       atelier_fastfetch_profile ;;
  esac
}

# Preserve explicit --config arguments. A normal `fastfetch` command uses
# the terminal-specific full profile (config-kitty/config-ghostty) or the
# portable ASCII/TTY fallback.
atelier_fastfetch() {
  local arg profile
  for arg in "$@"; do
    case "$arg" in
      -c|--config|-c=*|--config=*)
        command fastfetch "$@"
        return $?
        ;;
    esac
  done

  profile="$(atelier_fastfetch_profile)"
  if [[ -r "$profile" ]]; then
    command fastfetch --config "$profile" "$@"
  else
    command fastfetch "$@"
  fi
}
fastfetch() { atelier_fastfetch "$@"; }

# Run exactly one welcome/fallback profile in interactive shells with a TTY.
# Set ATELIER_FASTFETCH_DISABLE=1 to suppress the startup display.
atelier_fastfetch_autostart() {
  [[ "${ATELIER_FASTFETCH_DISABLE:-0}" != 1 ]] || return 0
  [[ $- == *i* && -t 1 ]] || return 0
  type -P fastfetch >/dev/null 2>&1 || return 0

  local profile
  profile="$(atelier_fastfetch_welcome_profile)"
  [[ -r "$profile" ]] || return 0
  command fastfetch --config "$profile"
}
atelier_fastfetch_autostart

atelier_neofetch_profile() {
  case "$(atelier_fastfetch_terminal)" in
    kitty)   printf '%s\n' "${XDG_CONFIG_HOME:-$HOME/.config}/neofetch/config-kitty.conf" ;;
    ghostty) printf '%s\n' "${XDG_CONFIG_HOME:-$HOME/.config}/neofetch/config-ghostty.conf" ;;
    *)       return 1 ;;
  esac
}

# Show the Atelier crest through Neofetch on Kitty/Ghostty only.
# Both `neo` and `neofetch` reject other terminals and virtual consoles.
atelier_neofetch() {
  local profile

  if ! profile="$(atelier_neofetch_profile)"; then
    printf '%s\n' 'command not found except using Kitty/Ghostty.' >&2
    return 1
  fi

  if [[ ! -r "$profile" ]]; then
    printf 'neofetch: profil Neofetch tidak ditemukan: %s\n' "$profile" >&2
    return 1
  fi
  if ! type -P neofetch >/dev/null 2>&1; then
    printf '%s\n' 'neofetch: neofetch belum terpasang.' >&2
    return 127
  fi

  command neofetch --config "$profile" "$@"
}
neo()      { atelier_neofetch "$@"; }
neofetch() { atelier_neofetch "$@"; }

# Added for Atelier/Nuroneko scripts
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac

# Optional Atelier shell snippets (system first, then user overrides).
for _atelier_shell_dir in /usr/share/atelier/shell.d \
    "${XDG_CONFIG_HOME:-$HOME/.config}/atelier/shell.d"; do
  [ -d "$_atelier_shell_dir" ] || continue
  for _atelier_shell_snippet in "$_atelier_shell_dir"/*.sh; do
    [ -r "$_atelier_shell_snippet" ] && . "$_atelier_shell_snippet"
  done
done
unset _atelier_shell_dir _atelier_shell_snippet
