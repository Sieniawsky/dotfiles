# dev: Rex + Claude Code workspaces

One command opens a project for working with Claude Code. Rex holds the work,
VS Code is optional and follows along, and the windows arrange themselves for
the laptop or the desk monitor.

```bash
dev web                  # open TrajektWeb
dev web my-feature       # ...in a git worktree for branch my-feature
dev --code web           # ...with VS Code alongside, following Rex
```

**Rex is the source of truth.** Switch projects by clicking a session in Rex's
sidebar, or by running `dev <project>` again. VS Code follows Rex, never the
other way round.

## Commands

| Command | What it does |
|---|---|
| `dev [--code\|--no-code] [project\|dir] [branch]` | Open (or switch to) a project's Rex session |
| `dev-done [project\|dir branch]` | Finish with a worktree: close its session, remove the worktree |
| `dev-auto [follow\|layout\|all] [on\|off]` | Switch automatic VS Code following and window layout on or off |
| `dev-layout [desk\|laptop]` | Arrange Rex and VS Code for your setup now |
| `proj NAME DIR` | Register a project: a `NAME` cd alias and a `dev` target |
| `dev-follow` | Background service: VS Code follows Rex, layout follows displays |

All of them tab-complete project names, and `dev`/`dev-done` complete branches.

## dev

```bash
dev                      # the current directory
dev web                  # a registered project (see proj)
dev ~/some/folder        # any folder
dev web my-feature       # worktree for branch my-feature
dev --code web           # also open VS Code, and keep it following this session
dev --no-code web        # stop VS Code following this session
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

`--code` is remembered per session. VS Code isn't opened by default.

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

Layout is applied when `dev` opens a project, and when a display is plugged
in or unplugged (after a 2-second pause for macOS to settle). Hammerspoon does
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

`dev-layout` arranges the Rex window and the VS Code window of every open
session that has `--code`. The session Rex showed last goes on top. Other VS
Code windows are left alone.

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

## VS Code following

When Rex switches to a session that has `--code`, `dev-follow` brings that
project's VS Code window forward (opening it if needed) and hands focus straight
back to Rex. Sessions without `--code` don't move VS Code. You'll see a short
focus flicker when it happens.

It only acts when Rex is the app in front, so it won't steal focus while you're
in another app.

## dev-auto: switching the automatic parts off

```bash
dev-auto                 # show status
dev-auto off             # both off (dev-auto on: both on)
dev-auto follow off      # VS Code stops following; no focus jumps
dev-auto layout off      # windows stay where you put them
dev-auto layout          # flip one
```

| Switch | Covers | Off means |
|---|---|---|
| `follow` | VS Code following Rex's session | switching sessions in Rex never touches VS Code |
| `layout` | rearranging on display changes, and when `dev` opens a project | windows stay put; `dev-layout` by hand still works |

Takes effect immediately and survives restarts. Turning `layout` off and
running `dev-layout` when you want it is a good way to arrange by hand but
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

For deeper reading, `dev --code` brings in VS Code.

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

`dev-follow` runs from launchd, so it doesn't read `local.zsh`. Automatic
re-layouts on display changes use the defaults for `DEV_DESK_MIN_WIDTH` and the
slots.

## One-time setup

- **Rex Remote Control.** Turn on Rex → Settings → General → Remote Control.
  Without it `dev` creates the session but can't switch Rex to it; you click it
  in the sidebar. Following and layout work either way.
- **`chezmoi apply`.** Installs the commands, lazygit and yazi, and the
  `com.sieniawsky.dev-follow` LaunchAgent that runs `dev-follow` at login.
- **Hammerspoon** must be running, with Accessibility access (System Settings →
  Privacy & Security → Accessibility). It's in the Brewfile, starts at login,
  and installs the `hs` command that `dev-layout` uses the first time it runs.

## How it works and where things live

| Piece | File |
|---|---|
| `dev`, `dev-done`, `dev-auto` | [home/dot_config/zsh/functions/](../home/dot_config/zsh/functions/) (zsh functions, loaded on first use) |
| completion | `functions/_dev`, `functions/_dev-auto` |
| `dev-layout`, `dev-follow` | [home/dot_local/bin/](../home/dot_local/bin/) (scripts, so launchd can run them) |
| LaunchAgent setup | [run_onchange_after_55-dev-follow.sh.tmpl](../home/.chezmoiscripts/run_onchange_after_55-dev-follow.sh.tmpl) |
| state | `~/.local/state/dev/`: `sessions/<id>` (folder, follow on/off), `current` (last session shown), `disabled-follow` / `disabled-layout` |
| log | `~/Library/Logs/dev-follow.log` |

**How VS Code knows Rex switched.** Rex has no "session switched" event. But
whenever the Rex app shows a session it re-sizes that session's panes, and those
`size_changed` events name the app as their owner. `dev-follow` watches
`rex events` for them; a change in which session they come from is a switch.
This is undocumented Rex behaviour, so a Rex update could change it. If
following stops working, check the log, or run `dev-follow -v` in a terminal
to watch.

**How layout knows the setup.** `dev-layout` reads the screens and window
positions with CoreGraphics (via `osascript`), and `dev-follow` checks the
screen list every 3 seconds.

## Troubleshooting

| Problem | Try |
|---|---|
| `dev` says it couldn't switch Rex | it retries for 5s and prints Rex's reason; check Remote Control is on (see one-time setup), or click the session |
| VS Code stopped following | `dev-auto` (is follow on?); is the session `--code`? `launchctl list \| grep dev-follow`; the log |
| Windows didn't rearrange after plugging in | `dev-auto` (is layout on?); run `dev-layout`; check Hammerspoon is running and has Accessibility access |
| `dev-layout` says the hs command is missing | open Hammerspoon once; it installs `hs` next to Homebrew's commands |
| A window landed on the laptop screen at the desk | run `dev-layout` |
| Restart the background service | `launchctl kickstart -k gui/$(id -u)/com.sieniawsky.dev-follow` |
| `rex: command not found` | the commands find Rex inside the app; to use `rex` yourself, install its CLI from Rex |
