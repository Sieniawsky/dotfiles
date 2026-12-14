# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

export SIENIAWSKY=~/sieniawsky

# Load Antigen
source $SIENIAWSKY/antigen.zsh

# Load Antigen configs
antigen init ~/.antigenrc

alias home='cd ~'
alias code='cd ~/sieniawsky'
alias traj='cd ~/trajekt'
alias web='cd ~/trajekt/TrajektWeb'
alias vision='cd ~/trajekt/TrajektVision'
alias infra='cd ~/trajekt/TrajektInfrastructure'
alias tds='cd ~/trajekt/TrajektDataScience'
alias core='cd ~/trajekt/TrajektCore'
alias arc='cd ~/trajekt/ArcMachine'
alias bull='cd ~/trajekt/bullpen'
alias cont='cd ~/trajekt/TrajektContracts'
alias arcup='source ./arc-py3.12/bin/activate && source ./mocks.env && sudo ./start_mock.bash MartinSandbox'
alias la='ls -la'
alias reload='source ~/.zshrc'
alias dotfile='pico ~/.zshrc'
alias apply='antigen apply'
alias prune='git remote prune origin'
alias pruned='git remote prune origin --dry-run'

# Path trash
export PYENV_PATH="$HOME/.pyenv"
export PATH="$PYENV_ROOT/bin:$PATH"
export PATH="$PATH:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:/usr/local/sbin:~/bin"

# Trajekt
export TRAJEKT_HOME=$HOME/trajekt
export TRAJEKT_OPS_RO_PROFILE=trajekt-web-infra   # read-only tier (status/logs/diff)
export WORKER_SECRET_PROFILE=trajekt-web-infra    # secret verify/get/set (already the default)
source "$TRAJEKT_HOME/TrajektWeb/scripts/trajekt.zsh"

eval "$(pyenv init -)"

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

[ -s "/Users/martinsieniawski/.scm_breeze/scm_breeze.sh" ] && source "/Users/martinsieniawski/.scm_breeze/scm_breeze.sh"

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

. "$HOME/.local/bin/env"

# AsyncAPI CLI Autocomplete

ASYNCAPI_AC_ZSH_SETUP_PATH=/Users/martinsieniawski/Library/Caches/@asyncapi/cli/autocomplete/zsh_setup && test -f $ASYNCAPI_AC_ZSH_SETUP_PATH && source $ASYNCAPI_AC_ZSH_SETUP_PATH; # asyncapi autocomplete setup


