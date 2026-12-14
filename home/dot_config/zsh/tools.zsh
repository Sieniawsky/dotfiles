# Tool integrations for interactive shells.

# mise: node/python/etc. versions. Replaces pyenv and nvm.
# Reads .nvmrc / .node-version / .python-version in projects (see ~/.config/mise/config.toml).
(( $+commands[mise] )) && eval "$(mise activate zsh)"

# uv, if installed by its own installer rather than Homebrew.
[[ -r "$HOME/.local/bin/env" ]] && source "$HOME/.local/bin/env"

# SCM Breeze. chezmoi clones it to ~/.scm_breeze (see .chezmoiexternal.toml).
# Loaded after the oh-my-zsh git plugin, as before, so its aliases win.
[[ -s "$HOME/.scm_breeze/scm_breeze.sh" ]] && source "$HOME/.scm_breeze/scm_breeze.sh"
