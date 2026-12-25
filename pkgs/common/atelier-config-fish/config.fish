# CORE
set fish_greeting

# MISE 

set -gx PATH (string split " " $PATH | uniq)

set -x TLDR_COLOR_NAME magenta
set -x TLDR_COLOR_DESCRIPTION white
set -x TLDR_COLOR_EXAMPLE cyan
set -x TLDR_COLOR_COMMAND red

if status is-interactive
    ulimit -c 0
end

fish_add_path -m ~/.local/bin

# Atelier Fastfetch and Neofetch routing.
# Kitty and Ghostty use their terminal-specific profiles (and welcome cards).
# Other terminals and Linux virtual consoles use the portable ASCII profile with
# Fastfetch's built-in Artix logo.
function atelier_fastfetch_terminal
    if set -q KITTY_WINDOW_ID; and test -n "$KITTY_WINDOW_ID"
        printf '%s\n' kitty
    else if set -q GHOSTTY_RESOURCES_DIR; and test -n "$GHOSTTY_RESOURCES_DIR"
        printf '%s\n' ghostty
    else
        switch "$TERM"
            case xterm-kitty
                printf '%s\n' kitty
            case xterm-ghostty
                printf '%s\n' ghostty
            case '*'
                printf '%s\n' other
        end
    end
end

function atelier_fastfetch_config_home
    if set -q XDG_CONFIG_HOME; and test -n "$XDG_CONFIG_HOME"
        printf '%s\n' "$XDG_CONFIG_HOME"
    else
        printf '%s\n' "$HOME/.config"
    end
end

function atelier_fastfetch_profile
    set -l config_home (atelier_fastfetch_config_home)
    set -l dir "$config_home/fastfetch"

    switch (atelier_fastfetch_terminal)
        case kitty
            printf '%s\n' "$dir/config-kitty.jsonc"
        case ghostty
            printf '%s\n' "$dir/config-ghostty.jsonc"
        case '*'
            printf '%s\n' "$dir/config-ascii.jsonc"
    end
end

function atelier_fastfetch_welcome_profile
    set -l config_home (atelier_fastfetch_config_home)
    set -l dir "$config_home/fastfetch"

    switch (atelier_fastfetch_terminal)
        case kitty
            printf '%s\n' "$dir/welcome-kitty.jsonc"
        case ghostty
            printf '%s\n' "$dir/welcome-ghostty.jsonc"
        case '*'
            atelier_fastfetch_profile
    end
end

function fastfetch
    for arg in $argv
        switch "$arg"
            case -c --config '-c=*' '--config=*'
                command fastfetch $argv
                return $status
        end
    end

    set -l profile (atelier_fastfetch_profile)
    if test -r "$profile"
        command fastfetch --config "$profile" $argv
    else
        command fastfetch $argv
    end
end

# Run exactly one welcome/fallback profile in interactive shells with a TTY.
# Set ATELIER_FASTFETCH_DISABLE=1 to suppress the startup display.
function atelier_fastfetch_autostart
    if set -q ATELIER_FASTFETCH_DISABLE; and test "$ATELIER_FASTFETCH_DISABLE" = 1
        return 0
    end
    status is-interactive; or return 0
    test -t 1; or return 0
    type -q fastfetch; or return 0

    set -l profile (atelier_fastfetch_welcome_profile)
    test -r "$profile"; or return 0
    command fastfetch --config "$profile"
end
atelier_fastfetch_autostart

function atelier_neofetch_profile
    set -l config_home (atelier_fastfetch_config_home)

    switch (atelier_fastfetch_terminal)
        case kitty
            printf '%s\n' "$config_home/neofetch/config-kitty.conf"
        case ghostty
            printf '%s\n' "$config_home/neofetch/config-ghostty.conf"
        case '*'
            return 1
    end
end

# Show the Atelier crest through Neofetch on Kitty/Ghostty only.
# Both `neo` and `neofetch` reject other terminals and virtual consoles.
function atelier_neofetch
    set -l profile (atelier_neofetch_profile)

    if test $status -ne 0
        printf '%s\n' 'command not found except using Kitty/Ghostty.' >&2
        return 1
    end

    if not test -r "$profile"
        printf 'neofetch: profil Neofetch tidak ditemukan: %s\n' "$profile" >&2
        return 1
    end
    if not command -q neofetch
        printf '%s\n' 'neofetch: neofetch belum terpasang.' >&2
        return 127
    end

    command neofetch --config "$profile" $argv
end

function neo
    atelier_neofetch $argv
end

function neofetch
    atelier_neofetch $argv
end

# Optional Atelier fish snippets (system first, then user overrides).
begin
    set -l atelier_fish_user_config "$HOME/.config"
    if set -q XDG_CONFIG_HOME; and test -n "$XDG_CONFIG_HOME"
        set atelier_fish_user_config "$XDG_CONFIG_HOME"
    end

    for atelier_fish_dir in /usr/share/atelier/fish.d "$atelier_fish_user_config/atelier/fish.d"
        test -d "$atelier_fish_dir"; or continue
        set -l atelier_fish_snippets "$atelier_fish_dir"/*.fish
        for atelier_fish_snippet in $atelier_fish_snippets
            test -r "$atelier_fish_snippet"; and source "$atelier_fish_snippet"
        end
    end
end
