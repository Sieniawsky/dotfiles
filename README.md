# dotfiles

Gotta get your env cozy. One command takes a new Mac from nothing to a working setup:
shell, apps, language runtimes, editor and Claude Code config.

## New Mac

```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b "$HOME/.local/bin" init --apply Sieniawsky
```

That installs [chezmoi](https://www.chezmoi.io), clones this repo to `~/.local/share/chezmoi`, and then:

1. Installs Homebrew (asks for your password) and everything in the [Brewfile](home/dot_config/homebrew/Brewfile):
   GitHub CLI, VS Code and its extensions, Slack, OrbStack, Hammerspoon, mise, uv, antidote, ...
2. Writes your shell config, mise config, Claude Code config and VS Code settings.
3. Installs node and python with mise, and Claude Code with Anthropic's native installer (updates itself).
4. Applies a few macOS settings.

Then, by hand:

- `gh auth login`
- Sign in to Slack.
- Install [Rex](https://www.superlogical.com/rex/download) (no Homebrew package), then run `chezmoi apply` again so it runs `rex skill setup` and connects to Claude Code.
- Open Hammerspoon once and allow it under System Settings → Privacy & Security → Accessibility. Then open VS Code once.

## Day to day

| To... | Run |
|---|---|
| Edit a config file and apply it | `chezmoi edit --apply ~/.zshrc` (or `dotfile` for `.zshrc`) |
| Go to the repo to commit/push | `dots` (= `chezmoi cd`) |
| Pull the latest on another machine | `dotsup` (= `chezmoi update`) |
| Start tracking a new file | `chezmoi add ~/.something` |
| Copy changes made outside chezmoi back into the repo | `chezmoi re-add` |
| See what `apply` would change | `chezmoi diff` |
| Install a new app or CLI | add it to the Brewfile, then `apply` (runs `brew bundle`) |
| Reload the shell | `reload` |

## Working on a project

`dev web` opens a project in Rex: Claude Code with a terminal, plus Git (lazygit)
and Files (yazi) tabs. Add a branch (`dev web my-feature`) to work in a git
worktree, or `--code` to bring in VS Code. Windows arrange themselves for the
laptop or the desk monitor. Full reference: [docs/dev.md](docs/dev.md).

## Where things go

```
home/                                 everything chezmoi places in ~ (dot_ = ".")
├── dot_zprofile                      PATH: Homebrew, ~/.local/bin, mise shims
├── dot_zshrc                         thin: loads ~/.config/zsh/*
├── dot_config/
│   ├── zsh/
│   │   ├── zsh_plugins.txt           antidote plugin list (was .antigenrc)
│   │   ├── plugins.zsh tools.zsh aliases.zsh
│   │   ├── functions/                your zsh functions, one file each, loaded on first use
│   │   └── work/                     one file per company/client: trajekt.zsh
│   ├── homebrew/Brewfile             every app and CLI
│   ├── mise/config.toml              default node/python versions
│   └── git/ignore                    global gitignore
├── dot_hammerspoon/                 Hammerspoon: window shortcuts (Ctrl+Opt) and dev-layout's window placement
├── dot_local/bin/                    scripts on PATH, callable by agents and hooks too (claude-plugins-save)
├── dot_claude/
│   ├── skills/ agents/ commands/     Claude Code customizations
│   └── modify_settings.json          merges .chezmoitemplates/claude-settings.json into ~/.claude/settings.json
├── .chezmoiscripts/                  install steps, in order (see file names)
└── .chezmoiexternal.toml             things downloaded for you (scm_breeze)
vscode/                               VS Code settings.json, keybindings.json, snippets/ (symlinked into place)
claude/CLAUDE.md                      your global CLAUDE.md (symlinked into place)
scripts/capture-from-this-mac.sh      one-time: pull config off your current Mac
docs/dev.md                           reference for dev, dev-code, dev-done, dev-auto, dev-layout
```

**Zsh functions or scripts?** Put helpers you type in `home/dot_config/zsh/functions/<name>`
(the file body is the function body). Put helpers that Claude Code, Rex, hooks or other
programs should be able to run in `home/dot_local/bin/executable_<name>`: they work
from any shell and any process, not only an interactive zsh.

**Claude Code settings.** `~/.claude/settings.json` is also written by Claude Code itself and
by Rex (hooks). So chezmoi doesn't overwrite it: it merges the keys in
`home/.chezmoitemplates/claude-settings.json` on top. Keys in the repo win; lists such as a
hook event's hooks are replaced rather than merged, so leave hooks for events Rex uses out of the repo.

**Claude Code plugins.** Install them as usual (`/plugin` or `claude plugin install`), then run
`claude-plugins-save` and commit. That copies `enabledPlugins` and `extraKnownMarketplaces`
from `~/.claude/settings.json` into the repo, removals included. On other machines,
`chezmoi update` merges them in and installs anything new. The plugin files themselves
(`~/.claude/plugins/`) are downloads and machine state, so they stay out of git. Until you
save, a plugin you disabled or uninstalled comes back on the next `chezmoi apply`, because the
repo still lists it.

**App-edited files** (VS Code settings, `CLAUDE.md`) are symlinks into this repo, so changes
you make in the app show up in `git status` directly.

**Machine-only settings** go in `~/.config/zsh/local.zsh`, which isn't tracked.

## Moving your current Mac over (once)

```bash
git clone https://github.com/Sieniawsky/dotfiles ~/.local/share/chezmoi
```

```bash
cd ~/.local/share/chezmoi && ./scripts/capture-from-this-mac.sh
```

It copies in `~/.p10k.zsh`, VS Code settings and extensions, `CLAUDE.md`, skills/agents/commands,
Claude Code settings (minus hooks) and gh preferences, and lists Homebrew packages not yet in
the Brewfile. Review with `git diff`, commit, then:

```bash
chezmoi init --apply
```

Your current `~/.zshrc` is replaced. pyenv and nvm are replaced by mise, which reads your
projects' `.python-version` and `.nvmrc`. Recreate virtualenvs such as `arc-py3.12` with
mise's python if they break.

## CI

[`.github/workflows/ci.yml`](.github/workflows/ci.yml) runs on every PR and push to
`main`, on Linux: shellcheck on the setup scripts (rendered as if on a Mac) and a
zsh syntax check. Nothing in CI runs the full setup; test that on a real Mac.
