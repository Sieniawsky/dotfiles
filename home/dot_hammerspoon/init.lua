-- Hammerspoon config (managed by chezmoi from home/dot_hammerspoon).
--
-- Window sizing from the keyboard, on Ctrl+Opt with the keys Rectangle used,
-- and the window placement dev-layout asks for through the `hs` command.

require("hs.ipc")
-- The `hs` command line tool, next to Homebrew's commands, for dev-layout.
local prefix = hs.fs.attributes("/opt/homebrew") and "/opt/homebrew" or "/usr/local"
if not hs.ipc.cliStatus(prefix) then hs.ipc.cliInstall(prefix) end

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
