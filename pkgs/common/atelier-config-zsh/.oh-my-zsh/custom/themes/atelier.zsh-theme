# Atelier theme: full Nerd Font prompt in GUI terminals, plain ASCII on Linux VT.

case "${TERM:-}:$(tty 2>/dev/null)" in
  linux:*|dumb:*|*:/dev/tty*)
    # Linux virtual consoles do not use the Nerd Font installed for Plasma.
    PROMPT='%n@%m:%~ %# '
    RPROMPT=''
    ZSH_THEME_GIT_PROMPT_PREFIX=' git:('
    ZSH_THEME_GIT_PROMPT_SUFFIX=')'
    ZSH_THEME_GIT_PROMPT_DIRTY='*'
    ZSH_THEME_GIT_PROMPT_CLEAN=''
    ;;
  *)
    if [[ "$USER" == "root" ]]; then
      PROMPT="%(?:%{$fg_bold[red]%}%{$fg_bold[yellow]%}%{$fg_bold[red]%}:%{$fg_bold[red]%})"
      PROMPT+='%{$fg[cyan]%}   %c%{$reset_color%} $(git_prompt_info)'
    else
      PROMPT="%(?:%{$fg_bold[red]%}%{$fg_bold[green]%}%{$fg_bold[yellow]%}:%{$fg_bold[red]%})"
      PROMPT+='%{$fg[cyan]%}   %c%{$reset_color%} $(git_prompt_info)'
    fi
    ZSH_THEME_GIT_PROMPT_PREFIX="%{$fg_bold[blue]%}  git:(%{$fg[magenta]%}"
    ZSH_THEME_GIT_PROMPT_SUFFIX="%{$reset_color%} "
    ZSH_THEME_GIT_PROMPT_DIRTY="%{$fg[blue]%}) %{$fg[red]%}"
    ZSH_THEME_GIT_PROMPT_CLEAN="%{$fg[blue]%}) %{$fg[green]%}"
    ;;
esac
