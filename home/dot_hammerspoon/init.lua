-- Hammerspoon config (managed by chezmoi from home/dot_hammerspoon).
--
-- Window sizing from the keyboard, on Ctrl+Opt with the keys Rectangle used,
-- and the window placement dev-layout asks for through the `hs` command.

require("hs.ipc")
-- The `hs` command line tool, next to Homebrew's commands, for dev-layout.
-- Checked by the binary alone: Hammerspoon 1.1.1 ships no hs.1 man page, so
-- cliStatus always calls the install incomplete.
local prefix = hs.fs.attributes("/opt/homebrew") and "/opt/homebrew" or "/usr/local"
if not hs.fs.attributes(prefix .. "/bin/hs") then hs.ipc.cliInstall(prefix) end

-- Load the extensions windows.lua uses now. Loaded lazily on first use of
-- hs.<name> (require alone doesn't count), each prints "-- Loading extension:
-- ..." into the reply of whatever `hs -c` call touched it first.
local _ = { hs.application, hs.window, hs.screen }

hs.autoLaunch(true)
-- Window moves need Accessibility; ask for it (opens the macOS prompt) if missing.
if not hs.accessibilityState() then hs.accessibilityState(true) end
hs.window.animationDuration = 0

windows = require("windows")   -- global, so `hs -c` can reach it

-- Ctrl+Opt + key moves the window in front.
local keys = {
  ["return"] = "maximize",
  e = "first-two-thirds",   r = "center-two-thirds",   t = "last-two-thirds",
  d = "first-third",                                   g = "last-third",
  u = "top-left",           i = "top-right",
  j = "bottom-left",        k = "bottom-right",
}
for key, slot in pairs(keys) do
  hs.hotkey.bind({ "ctrl", "alt" }, key, function()
    local win = hs.window.focusedWindow()
    if win then windows.move(win, slot) end
  end)
end

-- Reload when chezmoi (or you) changes a .lua file here.
configWatcher = hs.pathwatcher.new(hs.configdir, function(files)
  for _, f in ipairs(files) do
    if f:sub(-4) == ".lua" then hs.reload() return end
  end
end):start()
