# dev: Rex + Claude Code workspaces

One command opens a project for working with Claude Code. Rex holds the work,
VS Code comes in when you ask for it, and windows are arranged for the laptop
or the desk monitor.

```bash
dev web                  # open TrajektWeb
dev web my-feature       # ...in a git worktree for branch my-feature
dev --code web           # ...with VS Code alongside
dev-code web             # open or bring forward VS Code on TrajektWeb
```

**Rex is the source of truth.** Switch projects by clicking a session in Rex's
sidebar, or by running `dev <project>` again. VS Code doesn't move on its own:
run `dev-code <project>` when you want it.

## Commands

| Command | What it does |
|---|---|
| `dev [--code] [project\|dir] [branch]` | Open (or switch to) a project's Rex session |
| `dev-code [project\|dir] [branch]` | Open VS Code on a project, or bring its window forward, and place it |
| `dev-done [project\|dir branch]` | Finish with a worktree: close its session, remove the worktree |
| `dev-layout [desk\|laptop]` | Arrange Rex and VS Code for your setup now |
| `dev-auto [on\|off]` | Switch off placing windows when `dev`/`dev-code` open them |
| `proj NAME DIR` | Register a project: a `NAME` cd alias and a `dev` target |

All of them tab-complete project names, and `dev`/`dev-code`/`dev-done` complete branches.

## dev

```bash
dev                      # the current directory
dev web                  # a registered project (see proj)
dev ~/some/folder        # any folder
dev web my-feature       # worktree for branch my-feature
dev --code web           # also open VS Code on it (the same as dev-code after)
dev --help               # usage and the list of projects
```

Each project gets one Rex session, labelled with the project's alias (`web`),
or `web/my-feature` for a worktree. Running `dev` again for the same project or
branch switches to that session instead of opening another.

A session has three tabs:

| Tab | Holds |
|---|---|
| **Claude** | terminal (left, 35%) and Claude Code (right, 65%, focused) |
| **Git** | lazygit, full size |
| **Files** | yazi, full size |

Every program is started from a shell, so quitting one leaves a prompt to
start it again: `claude -c` resumes the last conversation, `lazygit` and `yazi`
restart the viewers. Sessions missing a tab get it the next time you run `dev`
on them (an old Review tab is left alone; close it yourself). Folders that
aren't git repos get no Git tab.

VS Code isn't opened unless you pass `--code` or run `dev-code`.

### Worktrees

`dev web my-feature` gives the branch its own checkout, so several Claude
sessions can work on different branches of one repo without touching each
other's files. Worktrees live next to the repo:

```
~/trajekt/TrajektWeb                     main checkout
~/trajekt/TrajektWeb.worktrees/my-feature
~/trajekt/TrajektWeb.worktrees/martin-fix-login   (slashes become dashes)
```

Which branch you get:

| The branch... | dev... |
|---|---|
| already has a worktree | reuses it |
| exists locally | checks it out in a new worktree |
| exists only on origin | creates it tracking `origin/<branch>` |
| doesn't exist anywhere | creates it from `origin/HEAD` (usually `main`), not tracking anything; `git push -u origin <branch>` when ready |

You can pass a worktree as the project too: `dev .` inside a worktree, or a
new branch from inside one. New worktrees always hang off the main checkout.

## dev-code

```bash
dev-code                 # the current git repo (or folder)
dev-code web             # a registered project
dev-code ~/some/folder   # any folder
dev-code web my-feature  # the worktree for branch my-feature (dev makes it)
```

If VS Code already has a window on that folder it comes forward; otherwise one
opens. Either way it's placed by the [window layout](#window-layout) rules for
the screens connected now: the left third at the desk, full screen on the
laptop. Other VS Code windows aren't touched.

## dev-done

```bash
dev-done web my-feature  # by project and branch
dev-done                 # inside a worktree: that one
```

Closes the worktree's Rex session and removes the worktree folder (and the
`<repo>.worktrees` folder once it's empty). The branch is kept; delete it with
`git branch -d my-feature` once it's merged. git refuses to remove a worktree
with uncommitted changes: commit, stash or discard them first. It won't touch
the main checkout.

## Window layout

| Setup | When | Layout |
|---|---|---|
| **desk** | a screen at least 2000 points wide is connected | VS Code in the left third, Rex in the right two thirds, both on the widest screen |
| **laptop** | no wide screen | Rex fills the screen, VS Code fills it behind Rex |

Layout is applied to the window `dev` or `dev-code` brings up. Nothing
watches the displays: after plugging in or unplugging a monitor, run
`dev-layout`. Hammerspoon does
the moving ([windows.lua](../home/dot_hammerspoon/windows.lua)). It picks each
window by app, and VS Code's by the folder name in its title, so it doesn't
matter which window is in front. Placing a window that's already in place
leaves it there.

```bash
dev-layout               # arrange for the screens connected now
dev-layout laptop        # force a setup
dev-layout desk
dev-layout --mode        # print the detected setup
```

`dev-layout` arranges the Rex window and every open VS Code window, keeping
their order, with Rex on top.

## Window shortcuts

Hammerspoon also sizes any window from the keyboard, with the keys Rectangle
used. All are Ctrl+Opt plus:

| Key | Window goes to |
|---|---|
| `Return` | full screen |
| `E` / `R` / `T` | left / centre / right two thirds |
| `D` / `G` | left / right third |
| `U` / `I` | top-left / top-right quarter |
| `J` / `K` | bottom-left / bottom-right quarter |

Pressing a key again leaves the window where it is. Change or add keys in
[init.lua](../home/dot_hammerspoon/init.lua); Hammerspoon reloads after
`chezmoi apply`.

## dev-auto: switching layout off

```bash
dev-auto                 # show whether it's on
dev-auto off             # dev and dev-code leave windows where the apps put them
dev-auto on
```

Survives restarts. `dev-layout` by hand works either way, so turning it off
and running `dev-layout` when you want it is a good way to arrange by hand but
still snap back.

## proj: registering projects

Projects are registered in [aliases.zsh](../home/dot_config/zsh/aliases.zsh)
(personal) and [work/trajekt.zsh](../home/dot_config/zsh/work/trajekt.zsh)
(work):

```zsh
proj web ~/trajekt/TrajektWeb
```

That one line makes `web` a `cd` alias and lets you run `dev web`. Current
projects: `sie`, `traj`, `web`, `vision`, `infra`, `tds`, `core`, `arc`,
`bull`, `cont`. `dev --help` lists them.

## The Git and Files tabs, for newcomers

**lazygit** (Git tab) shows what changed. Its panels are on the left (Status, Files,
Branches, Commits, Stash) and the diff is on the right.

| Key | Does |
|---|---|
| arrows, `Tab` / `1`–`5` | move, switch panel |
| `Enter` | open a file's or commit's diff |
| `Space` | stage / unstage a file |
| `c` | commit |
| `P` / `p` | push / pull |
| `?` | every key for the current panel |
| `q` | quit |

**yazi** (Files tab) browses the code with a preview of the selected file.

| Key | Does |
|---|---|
| arrows (or `h` `j` `k` `l`) | move; right/left enters/leaves folders |
| `Enter` | open the file in `$EDITOR` (pico) |
| `/` | find in the current folder |
| `.` | show/hide hidden files |
| `~` or `F1` | help |
| `q` | quit |

For deeper reading, `dev-code` brings in VS Code.

## Settings

Export these in `~/.config/zsh/local.zsh` (machine-only, not tracked), for
example `export DEV_CLAUDE_RATIO=70`. They need `export` because `dev-layout`
is a separate script:

| Variable | Default | Meaning |
|---|---|---|
| `DEV_CLAUDE_RATIO` | `65` | Claude's share of the Claude tab, in percent |
| `DEV_DESK_MIN_WIDTH` | `2000` | screen width in points that counts as a desk monitor |
| `DEV_CODE_SLOT` | `first-third` | VS Code's place in desk setup (a slot from `windows.lua`, such as `center-two-thirds`) |
| `DEV_REX_SLOT` | `last-two-thirds` | Rex's place in desk setup (a slot from `windows.lua`) |

## One-time setup

- **Rex Remote Control.** Turn on Rex → Settings → General → Remote Control.
  Without it `dev` creates the session but can't switch Rex to it; you click it
  in the sidebar. Layout and `dev-code` work either way.
- **`chezmoi apply`.** Installs the commands, lazygit and yazi. On a Mac that
  had the old `dev-follow` background service, it also stops and removes it.
- **Hammerspoon** must be running, with Accessibility access (System Settings →
  Privacy & Security → Accessibility). It's in the Brewfile, starts at login,
  and installs the `hs` command that `dev-layout` uses the first time it runs.

## How it works and where things live

| Piece | File |
|---|---|
| `dev`, `dev-code`, `dev-done`, `dev-auto` | [home/dot_config/zsh/functions/](../home/dot_config/zsh/functions/) (zsh functions, loaded on first use) |
| completion | `functions/_dev`, `functions/_dev-auto` |
| `dev-layout` | [home/dot_local/bin/](../home/dot_local/bin/) |
| state | `~/.local/state/dev/disabled-layout` (present when `dev-auto off`) |

**How layout knows the setup.** `dev-layout` reads the screens with AppKit (via
`osascript`) each time it runs.

## Troubleshooting

| Problem | Try |
|---|---|
| `dev` says it couldn't switch Rex | it retries for 5s and prints Rex's reason; check Remote Control is on (see one-time setup), or click the session |
| Windows are wrong after plugging in or unplugging | run `dev-layout` (nothing does it on its own) |
| `dev`/`dev-code` didn't place a window | `dev-auto` (is layout on?); check Hammerspoon is running and has Accessibility access |
| `dev-layout` says the hs command is missing | open Hammerspoon once; it installs `hs` next to Homebrew's commands |
| A window landed on the laptop screen at the desk | run `dev-layout` |
| `rex: command not found` | the commands find Rex inside the app; to use `rex` yourself, install its CLI from Rex |
