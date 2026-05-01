-- ================================
-- Minimal Option-key App Switcher
-- ================================

local hyper = {"alt"}

-- 🔁 Reload config
hs.hotkey.bind(hyper, "r", function()
  hs.reload()
  hs.alert.show("Reloaded 🚀")
end)

-- 🧩 Your apps (edit freely)
-- fullscreen = true to snap to full on focus
local apps = {
  o = { name = "Microsoft Outlook", fullscreen = true },
  h = { name = "Zen",               fullscreen = true },
  j = { name = "Microsoft Teams",   fullscreen = true },
  k = { name = "Ghostty",           fullscreen = true },
  d = { name = "Docker Desktop",    fullscreen = false },
}

-- 🔍 Get usable windows
local function getWindows(app)
  return hs.fnutils.filter(app:allWindows(), function(w)
    return w:isStandard()
  end)
end

-- Helper to fullscreen a specific window
local function fullscreenWindow(win)
  local screen = win:screen():frame()
  win:setFrame({ x = screen.x, y = screen.y, w = screen.w, h = screen.h })
end

-- 🚀 Launch or cycle logic
local function launchOrCycle(appName, fullscreen)
  local app = hs.application.get(appName)

  -- Not running → launch
  if not app then
    hs.application.launchOrFocus(appName)
    if fullscreen then
      hs.timer.doAfter(0.5, function()
        local w = hs.window.focusedWindow()
        if w then fullscreenWindow(w) end
      end)
    end
    return
  end

  app:unhide()

  local wins = getWindows(app)

  -- No windows → just activate
  if #wins == 0 then
    app:activate()
    return
  end

  local front = hs.window.frontmostWindow()

  -- If already in this app → cycle
  if front and front:application():name() == appName then
    for i, w in ipairs(wins) do
      if w:id() == front:id() then
        local nextWin = wins[(i % #wins) + 1]
        nextWin:focus()
        if fullscreen then fullscreenWindow(nextWin) end
        return
      end
    end
  end

  -- Otherwise → focus first window
  wins[1]:focus()
  if fullscreen then fullscreenWindow(wins[1]) end
end

-- 🔑 Bind all keys
for key, app in pairs(apps) do
  hs.hotkey.bind(hyper, key, function()
    launchOrCycle(app.name, app.fullscreen)
  end)
end

-- ================================
-- Window Snapping (Ctrl+Alt)
-- ================================

local snap = {"ctrl", "alt"}

local function snap_window(position)
  local win = hs.window.focusedWindow()
  if not win then return end
  local screen = win:screen():frame()
  local f = {}

  if position == "left" then
    f = { x = screen.x, y = screen.y, w = screen.w / 2, h = screen.h }
  elseif position == "right" then
    f = { x = screen.x + screen.w / 2, y = screen.y, w = screen.w / 2, h = screen.h }
  elseif position == "up" then
    f = { x = screen.x, y = screen.y, w = screen.w, h = screen.h / 2 }
  elseif position == "down" then
    f = { x = screen.x, y = screen.y + screen.h / 2, w = screen.w, h = screen.h / 2 }
  elseif position == "full" then
    f = { x = screen.x, y = screen.y, w = screen.w, h = screen.h }
  elseif position == "top-left" then
    f = { x = screen.x, y = screen.y, w = screen.w / 2, h = screen.h / 2 }
  elseif position == "top-right" then
    f = { x = screen.x + screen.w / 2, y = screen.y, w = screen.w / 2, h = screen.h / 2 }
  elseif position == "bottom-left" then
    f = { x = screen.x, y = screen.y + screen.h / 2, w = screen.w / 2, h = screen.h / 2 }
  elseif position == "bottom-right" then
    f = { x = screen.x + screen.w / 2, y = screen.y + screen.h / 2, w = screen.w / 2, h = screen.h / 2 }
  end

  win:setFrame(f)
end

-- Halves
hs.hotkey.bind(snap, "left", function() snap_window("left") end)
hs.hotkey.bind(snap, "right", function() snap_window("right") end)
hs.hotkey.bind(snap, "up", function() snap_window("up") end)
hs.hotkey.bind(snap, "down", function() snap_window("down") end)

-- Fullscreen
hs.hotkey.bind(snap, "return", function() snap_window("full") end)

-- Quarters
hs.hotkey.bind(snap, "u", function() snap_window("top-left") end)
hs.hotkey.bind(snap, "i", function() snap_window("top-right") end)
hs.hotkey.bind(snap, "j", function() snap_window("bottom-left") end)
hs.hotkey.bind(snap, "k", function() snap_window("bottom-right") end)

-- ================================
-- Option+I: Split Layout (Ghostty left, Zen right)
-- ================================

hs.hotkey.bind(hyper, "i", function()
  local splitLayout = {
    {"Ghostty", nil, hs.screen.mainScreen(), hs.layout.left50},
    {"Zen",     nil, hs.screen.mainScreen(), hs.layout.right50},
  }
  hs.layout.apply(splitLayout)
  -- Raise both windows to the front
  local ghostty = hs.application.get("Ghostty")
  local zen = hs.application.get("Zen")
  if zen then zen:mainWindow():raise() end
  if ghostty then ghostty:mainWindow():raise() end
end)

-- 🔔 Startup message
hs.alert.show("Hammerspoon loaded ⚡")
