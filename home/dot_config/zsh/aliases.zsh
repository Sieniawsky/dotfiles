# Personal aliases. Work aliases go in work/<company>.zsh.

export SIENIAWSKY=~/sieniawsky

alias home='cd ~'
# Was `code`, which hid VS Code's `code` command (`code .`).
alias sie='cd ~/sieniawsky'
alias la='ls -la'
alias reload='exec zsh'
alias prune='git remote prune origin'
alias pruned='git remote prune origin --dry-run'

# dotfiles (chezmoi)
alias dots='chezmoi cd'                     # jump to the dotfiles repo
alias dotfile='chezmoi edit --apply ~/.zshrc'
alias apply='chezmoi apply -v'              # was `antigen apply`
alias dotsup='chezmoi update -v'            # pull latest dotfiles and apply
