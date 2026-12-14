# Personal aliases. Work aliases go in work/<company>.zsh.

export SIENIAWSKY=~/sieniawsky

# Projects. `proj NAME DIR` makes a `NAME` alias that cd's to DIR and lets
# `dev NAME [branch]` open a Rex + Claude + VS Code workspace for it.
typeset -gA proj_dirs
proj() { proj_dirs[$1]=${2:A}; alias $1="cd ${(q)2:A}"; }

alias home='cd ~'
# Was `code`, which hid VS Code's `code` command (`code .`).
proj sie   ~/sieniawsky
alias la='ls -la'
alias reload='exec zsh'
alias prune='git remote prune origin'
alias pruned='git remote prune origin --dry-run'

# dotfiles (chezmoi)
alias dots='chezmoi cd'                     # jump to the dotfiles repo
alias dotfile='chezmoi edit --apply ~/.zshrc'
alias apply='chezmoi apply -v'              # was `antigen apply`
alias dotsup='chezmoi update -v'            # pull latest dotfiles and apply
