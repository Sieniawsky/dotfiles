#!/bin/bash
# One-time: copy the config that only exists on your current Mac into this repo,
# so the next Mac gets it too. Run from the repo on your current Mac:
#
#   ./scripts/capture-from-this-mac.sh
#
# It only copies files into the repo. Review with `git diff`, commit, then run
# `chezmoi init --apply --source "$PWD"` on this Mac to switch it over.
set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"
cz() { chezmoi --source "$repo" "$@"; }
note() { printf '==> %s\n' "$*"; }

command -v chezmoi >/dev/null || { echo "Install chezmoi first: brew install chezmoi"; exit 1; }

# Prompt
if [[ -f ~/.p10k.zsh ]]; then
  note "Powerlevel10k config (~/.p10k.zsh)"
  cz add ~/.p10k.zsh
fi

# VS Code: settings, keybindings, snippets into vscode/; extensions into the Brewfile.
vscode="$HOME/Library/Application Support/Code/User"
for f in settings.json keybindings.json; do
  if [[ -f "$vscode/$f" && ! -L "$vscode/$f" ]]; then
    note "VS Code $f"
    cp "$vscode/$f" "$repo/vscode/$f"
  fi
done
if [[ -d "$vscode/snippets" && ! -L "$vscode/snippets" ]] && [[ -n "$(ls -A "$vscode/snippets")" ]]; then
  note "VS Code snippets"
  cp -R "$vscode/snippets" "$repo/vscode/"
fi
brewfile="$repo/home/dot_config/homebrew/Brewfile"
if command -v code >/dev/null; then
  note "VS Code extensions -> Brewfile"
  code --list-extensions | while read -r ext; do
    grep -qi "^vscode \"$ext\"" "$brewfile" || echo "vscode \"$ext\"" >> "$brewfile"
  done
fi

# Claude Code: CLAUDE.md, skills, agents, commands, and your settings (without hooks,
# which Rex manages).
if [[ -f ~/.claude/CLAUDE.md && ! -L ~/.claude/CLAUDE.md ]]; then
  note "Claude Code CLAUDE.md"
  cp ~/.claude/CLAUDE.md "$repo/claude/CLAUDE.md"
fi
for d in skills agents commands; do
  if [[ -d ~/.claude/$d ]] && [[ -n "$(ls -A ~/.claude/$d)" ]]; then
    note "Claude Code $d/ (review: drop anything Rex installed)"
    cz add --recursive ~/.claude/$d
  fi
done
if [[ -f ~/.claude/settings.json ]]; then
  note "Claude Code settings.json (minus hooks)"
  jq 'del(.hooks) | {"$schema": "https://json.schemastore.org/claude-code-settings.json"} + .' \
    ~/.claude/settings.json > "$repo/home/.chezmoitemplates/claude-settings.json"
fi

# GitHub CLI preferences (not the login token, which lives in hosts.yml).
if [[ -f ~/.config/gh/config.yml ]]; then
  note "gh config.yml"
  cz add ~/.config/gh/config.yml
fi

# Homebrew: show what's installed here but not in the Brewfile, to copy across by hand.
if command -v brew >/dev/null; then
  note "Installed with Homebrew but not in the Brewfile (add the ones you want):"
  brew bundle dump --file=- --no-vscode 2>/dev/null | while read -r line; do
    grep -qF "$line" "$brewfile" || echo "    $line"
  done
fi

cat <<MSG

Not captured automatically:
  - Rectangle: Settings > General > Export, save as $repo/rectangle/RectangleConfig.json
  - ~/.gitconfig: if you want it, check it has no tokens, then: chezmoi --source "$repo" add ~/.gitconfig

Next: cd "$repo" && git status && git diff
MSG
