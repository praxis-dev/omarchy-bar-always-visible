-- Bar always visible: a fullscreen app fills the screen below the bar instead
-- of covering it.
--
-- Loaded by a dofile line in ~/.config/hypr/bindings.lua.
--
-- How it works: Hyprland keeps two fullscreen states per window, the one it
-- lays the window out by and the one it tells the app. When a window goes
-- fullscreen, this script changes the first to "maximized" and leaves the
-- second at "fullscreen". The app still hides its own toolbars and tabs, as in
-- real fullscreen, but the window stops at the bar.

local M = {}

-- Windows that keep real fullscreen, over the bar: Lua patterns matched
-- against the window class. The screensaver has to cover everything.
M.real_fullscreen = { "^org%.omarchy%.screensaver$" }

-- Remove gaps, border and rounding around a window that fills the workspace,
-- so it sits flush against the bar and the screen edges. This also applies to
-- windows maximized by hand (Full width, SUPER + ALT + F).
M.flush = true

local NONE, MAXIMIZED, FULLSCREEN = 0, 1, 2

-- Windows this script holds below the bar, by address.
local held = {}

function M.keeps_real_fullscreen(window)
  local class = window.class or ""
  for _, pattern in ipairs(M.real_fullscreen) do
    if class:match(pattern) then
      return true
    end
  end
  return false
end

local function set_state(window, internal, client)
  hl.dispatch(hl.dsp.window.fullscreen_state({ internal = internal, client = client, window = window }))
end

function M.update(window)
  if not window or not window.mapped then
    return
  end
  local address = window.address

  if window.fullscreen == FULLSCREEN and not M.keeps_real_fullscreen(window) then
    if held[address] then
      -- Already held below the bar and asked to go fullscreen again: that is
      -- the fullscreen key pressed a second time, so leave fullscreen.
      held[address] = nil
      set_state(window, NONE, NONE)
    else
      held[address] = true
      set_state(window, MAXIMIZED, FULLSCREEN)
    end
  elseif held[address] and window.fullscreen == MAXIMIZED and window.fullscreen_client ~= FULLSCREEN then
    -- The app left fullscreen by itself (Escape in a video): Hyprland dropped
    -- the app's state but kept the window maximized.
    held[address] = nil
    set_state(window, NONE, NONE)
  elseif window.fullscreen == MAXIMIZED and window.fullscreen_client == FULLSCREEN then
    -- Put in this state by something else, for example a script that hands
    -- fullscreen from one window to the next. Without this, the fullscreen key
    -- would have to be pressed twice to leave.
    held[address] = true
  elseif window.fullscreen ~= MAXIMIZED then
    held[address] = nil
  end
end

-- The state is still being committed when the event fires, so act just after.
hl.on("window.fullscreen", function(window)
  hl.timer(function()
    M.update(window)
  end, { type = "oneshot", timeout = 1 })
end)

-- An app leaving fullscreen by itself raises no fullscreen event while the
-- window stays maximized, but the window's rules are worked out again.
hl.on("window.update_rules", function(window)
  if window and held[window.address] then
    hl.timer(function()
      M.update(window)
    end, { type = "oneshot", timeout = 1 })
  end
end)

-- Forgets windows that are gone. A destroyed window may arrive without its
-- address, so the list is checked against the windows that still exist.
function M.forget_closed()
  local open = {}
  for _, window in ipairs(hl.get_windows()) do
    if window.address then
      open[window.address] = true
    end
  end
  for address in pairs(held) do
    if not open[address] then
      held[address] = nil
    end
  end
end

hl.on("window.destroy", function(window)
  if window and window.address then
    held[window.address] = nil
  end
  M.forget_closed()
end)

if M.flush then
  hl.workspace_rule({ workspace = "f[1]", gaps_in = 0, gaps_out = 0, no_border = true, no_rounding = true })
end

-- Windows that were fullscreen before this file was loaded.
for _, window in ipairs(hl.get_windows()) do
  if window.fullscreen == MAXIMIZED and window.fullscreen_client == FULLSCREEN then
    held[window.address] = true
  else
    M.update(window)
  end
end

return M
