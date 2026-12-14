# Load plugins with antidote, using a pre-built static file so startup stays fast.
# The bundle is only rebuilt when zsh_plugins.txt is newer than it.

zsh_plugins="$ZCONF/zsh_plugins"
zsh_plugins_static="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zsh_plugins.zsh"

if [[ ! "$zsh_plugins_static" -nt "${zsh_plugins}.txt" ]]; then
  if (( $+commands[brew] )) && [[ -r "$(brew --prefix)/opt/antidote/share/antidote/antidote.zsh" ]]; then
    mkdir -p "${zsh_plugins_static:h}"
    (
      source "$(brew --prefix)/opt/antidote/share/antidote/antidote.zsh"
      antidote bundle <"${zsh_plugins}.txt" >|"$zsh_plugins_static"
    )
  else
    print -u2 "dotfiles: antidote not installed (brew install antidote); skipping plugins"
  fi
fi

[[ -r "$zsh_plugins_static" ]] && source "$zsh_plugins_static"
unset zsh_plugins zsh_plugins_static
