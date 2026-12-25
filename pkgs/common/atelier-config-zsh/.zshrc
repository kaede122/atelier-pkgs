# Atelier default Zsh configuration

# Arch Linux package installation of Oh My Zsh.
export ZSH="${ZSH:-$HOME/.oh-my-zsh}"
export ZSH_CUSTOM="${ZSH_CUSTOM:-$ZSH/custom}"

# Disable Oh My Zsh automatic updates; package updates are managed by pacman.
zstyle ':omz:update' mode disabled

# Use the bundled Atelier prompt on virtual consoles. It has a plain-ASCII
# branch for TERM=linux/dumb and /dev/tty*, so it does not require Nerd Fonts.
# Graphical terminals keep the supplied Powerlevel10k theme and preset.
if [[ "${TERM:-}" == "linux" || "${TERM:-}" == "dumb" || "$(tty 2>/dev/null)" == /dev/tty* ]]; then
  ZSH_THEME="ys"
else
  ZSH_THEME="atelier"
fi

source "$ZSH/oh-my-zsh.sh"

# Rehash when package transactions update the command cache.
zshcache_time="$(date +%s%N)"
autoload -Uz add-zsh-hook
rehash_precmd() {
  if [[ -e /var/cache/zsh/pacman ]]; then
    local paccache_time="$(date -r /var/cache/zsh/pacman +%s%N)"
    if (( zshcache_time < paccache_time )); then
      rehash
      zshcache_time="$paccache_time"
    fi
  fi
}
add-zsh-hook precmd rehash_precmd

# Ghost-text suggestions from command history.
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'
if [[ -r "$ZSH_CUSTOM/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
  source "$ZSH_CUSTOM/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi

# Route Fastfetch and Neofetch by terminal emulator.
# Kitty and Ghostty use their terminal-specific profiles (and welcome cards).
# Other terminals and Linux virtual consoles use the portable ASCII profile
# with Fastfetch's built-in Artix logo.
atelier_fastfetch_terminal() {
  if [[ -n "${KITTY_WINDOW_ID:-}" ]]; then
    print -r -- kitty
  elif [[ -n "${GHOSTTY_RESOURCES_DIR:-}" ]]; then
    print -r -- ghostty
  else
    case "${TERM:-}" in
      xterm-kitty)   print -r -- kitty ;;
      xterm-ghostty) print -r -- ghostty ;;
      *)             print -r -- other ;;
    esac
  fi
}

atelier_fastfetch_profile() {
  local dir="${XDG_CONFIG_HOME:-$HOME/.config}/fastfetch"

  case "$(atelier_fastfetch_terminal)" in
    kitty)   print -r -- "$dir/config-kitty.jsonc" ;;
    ghostty) print -r -- "$dir/config-ghostty.jsonc" ;;
    *)       print -r -- "$dir/config-ascii.jsonc" ;;
  esac
}

# The first shell display is the compact welcome card on Kitty/Ghostty.
# Other terminals and Linux virtual consoles use config-ascii.jsonc.
atelier_fastfetch_welcome_profile() {
  local dir="${XDG_CONFIG_HOME:-$HOME/.config}/fastfetch"

  case "$(atelier_fastfetch_terminal)" in
    kitty)   print -r -- "$dir/welcome-kitty.jsonc" ;;
    ghostty) print -r -- "$dir/welcome-ghostty.jsonc" ;;
    *)       atelier_fastfetch_profile ;;
  esac
}

# Keep explicit --config arguments untouched. A normal `fastfetch` command
# uses config-kitty/config-ghostty or the portable ASCII/TTY fallback.
fastfetch() {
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

atelier_neofetch_profile() {
  case "$(atelier_fastfetch_terminal)" in
    kitty)   print -r -- "${XDG_CONFIG_HOME:-$HOME/.config}/neofetch/config-kitty.conf" ;;
    ghostty) print -r -- "${XDG_CONFIG_HOME:-$HOME/.config}/neofetch/config-ghostty.conf" ;;
    *)       return 1 ;;
  esac
}

# Show the Atelier crest through Neofetch on Kitty/Ghostty only.
# Both `neo` and `neofetch` reject other terminals and virtual consoles.
atelier_neofetch() {
  local profile

  if ! profile="$(atelier_neofetch_profile)"; then
    print -u2 -r -- 'command not found except using Kitty/Ghostty.'
    return 1
  fi

  if [[ ! -r "$profile" ]]; then
    print -u2 -r -- "neofetch: profil Neofetch tidak ditemukan: $profile"
    return 1
  fi
  if (( ! $+commands[neofetch] )); then
    print -u2 -r -- 'neofetch: neofetch belum terpasang.'
    return 127
  fi

  command neofetch --config "$profile" "$@"
}
neo()      { atelier_neofetch "$@"; }
neofetch() { atelier_neofetch "$@"; }

# Atelier aliases.
alias zshconfig="${EDITOR:-nano} ~/.zshrc"
alias ohmyzsh='dolphin "$ZSH"'

alias l='ls -lh'
alias ll='ls -lah'
alias la='ls -A'
alias lm='ls -m'
alias lr='ls -R'
alias lg='ls -l --group-directories-first'

alias gcl='git clone --depth 1'
alias gi='git init'
alias ga='git add'
alias gc='git commit -m'
alias gp='git push origin master'

# Syntax highlighting binds ZLE widgets and must load before hooks/wrappers that
# rely on _zsh_highlight (including history-substring-search below).
if [[ -r "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
  source "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi

# Fish-style substring history search with Up/Down, loaded after highlighting so
# it can hook into redraws instead of replacing the highlighting widgets.
if [[ -r "$ZSH_CUSTOM/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh" ]]; then
  source "$ZSH_CUSTOM/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh"

  zmodload zsh/terminfo 2>/dev/null
  if [[ -n "${terminfo[kcuu1]:-}" ]]; then
    bindkey -M emacs "$terminfo[kcuu1]" history-substring-search-up
    bindkey -M viins "$terminfo[kcuu1]" history-substring-search-up
  fi
  if [[ -n "${terminfo[kcud1]:-}" ]]; then
    bindkey -M emacs "$terminfo[kcud1]" history-substring-search-down
    bindkey -M viins "$terminfo[kcud1]" history-substring-search-down
  fi
  bindkey -M emacs '^[[A' history-substring-search-up
  bindkey -M emacs '^[[B' history-substring-search-down
  bindkey -M viins '^[[A' history-substring-search-up
  bindkey -M viins '^[[B' history-substring-search-down
fi

# Load the Powerlevel10k preset only when the graphical Powerlevel10k theme
# was selected. Sourcing it on Linux TTY would overwrite the ASCII Atelier prompt.
if [[ "$ZSH_THEME" == "powerlevel10k/powerlevel10k" && -r "$HOME/.p10k.zsh" ]]; then
  source "$HOME/.p10k.zsh"
fi

# Automatically show the Kitty/Ghostty welcome card, or the ASCII/TTY fallback.
# Set ATELIER_FASTFETCH_DISABLE=1 to suppress the automatic startup display.
atelier_fastfetch_autostart() {
  [[ -o interactive && "${ATELIER_FASTFETCH_DISABLE:-0}" != 1 && -t 1 ]] || return 0
  (( $+commands[fastfetch] )) || return 0

  local profile
  profile="$(atelier_fastfetch_welcome_profile)"
  [[ -r "$profile" ]] || return 0
  command fastfetch --config "$profile"
}
atelier_fastfetch_autostart

# Added for Atelier/Nuroneko scripts
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac

function wget() {
    command wget --hsts-file="${XDG_DATA_HOME}/wget-hsts" "$@"
}


function cd() {
    if [[ $@ == "...*" ]]; then
        builtin cd "${@//../..}"
    else
        builtin cd "$@"
    fi
}

function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	[ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
	rm -f -- "$tmp"
}

# Optional Atelier shell snippets (system first, then user overrides).
for _atelier_shell_dir in /usr/share/atelier/shell.d \
    "${XDG_CONFIG_HOME:-$HOME/.config}/atelier/shell.d"; do
  [ -d "$_atelier_shell_dir" ] || continue
  for _atelier_shell_snippet in "$_atelier_shell_dir"/*.sh(N); do
    [ -r "$_atelier_shell_snippet" ] || continue
    . "$_atelier_shell_snippet"
  done
done
unset _atelier_shell_dir _atelier_shell_snippet
