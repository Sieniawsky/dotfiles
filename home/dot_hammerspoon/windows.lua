-- Window slots, used by the keyboard shortcuts in init.lua and by dev-layout.
--
-- Unlike Rectangle, placing a window is always absolute: sending the same slot
-- twice leaves it where it is, and a window is picked by app (and title), not
-- by whatever happens to be in front.
local M = {}

-- x, y, width, height as fractions of the screen (menu bar and Dock excluded).
M.slots = {
  ["maximize"]          = {0,   0,   1,   1},
  ["first-third"]       = {0,   0,   1/3, 1},
  ["center-third"]      = {1/3, 0,   1/3, 1},
  ["last-third"]        = {2/3, 0,   1/3, 1},
  ["first-two-thirds"]  = {0,   0,   2/3, 1},
  ["center-two-thirds"] = {1/6, 0,   2/3, 1},
  ["last-two-thirds"]   = {1/3, 0,   2/3, 1},
  ["top-left"]          = {0,   0,   1/2, 1/2},
  ["top-right"]         = {1/2, 0,   1/2, 1/2},
  ["bottom-left"]       = {0,   1/2, 1/2, 1/2},
  ["bottom-right"]      = {1/2, 1/2, 1/2, 1/2},
}

-- Apps dev-layout names, and how to find them.
local apps = { Rex = "Rex", Code = "com.microsoft.VSCode" }

function M.widest()
  local best
  for _, s in ipairs(hs.screen.allScreens()) do
    if not best or s:fullFrame().w > best:fullFrame().w then best = s end
  end
  return best
end

-- move(win, slot[, screen]): put win in slot on screen (default: its own).
function M.move(win, slot, screen)
  local u = M.slots[slot]
  if not u then return "unknown slot " .. tostring(slot) end
  local f = (screen or win:screen()):frame()
  win:setFrame({ x = f.x + u[1] * f.w, y = f.y + u[2] * f.h, w = u[3] * f.w, h = u[4] * f.h }, 0)
  return "ok"
end

-- A window of app whose title has `name` as one of its " — "-separated parts
-- (VS Code's default title is "file — folder — Visual Studio Code").
local function byTitle(app, name)
  for _, w in ipairs(app:allWindows()) do
    if w:isStandard() then
      for part in ((w:title() or "") .. " — "):gmatch("(.-) — ") do
        if part == name then return w end
      end
    end
  end
end

-- place(app, slot, where, title): for dev-layout. app is "Rex" or "Code";
-- where is "widest" to move it to the widest screen, or "" to keep its screen;
-- title, if not "", picks the window by folder name. Returns "ok", or why not.
function M.place(appName, slot, where, title)
  -- Without Accessibility, apps show no windows and nothing can be moved.
  if not hs.accessibilityState() then
    return "Hammerspoon has no Accessibility permission (System Settings > Privacy & Security > Accessibility)"
  end
  local app = hs.application.get(apps[appName] or appName)
  if not app then return "no app" end
  local win
  if title and title ~= "" then
    win = byTitle(app, title)
  else
    win = app:mainWindow() or app:focusedWindow()
  end
  if not win then return "no window" end
  return M.move(win, slot, where == "widest" and M.widest() or nil)
end

-- placeAll(app, slot, where): every standard window of app, as place does.
function M.placeAll(appName, slot, where)
  if not hs.accessibilityState() then
    return "Hammerspoon has no Accessibility permission (System Settings > Privacy & Security > Accessibility)"
  end
  local app = hs.application.get(apps[appName] or appName)
  if not app then return "no app" end
  local screen = where == "widest" and M.widest() or nil
  for _, w in ipairs(app:allWindows()) do
    if w:isStandard() then
      local r = M.move(w, slot, screen)
      if r ~= "ok" then return r end
    end
  end
  return "ok"
end

return M
