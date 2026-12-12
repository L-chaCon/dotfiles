-- chaCon custom keybindings — ported from AeroSpace (macOS)
-- Uses ALT as the primary modifier to mirror the macOS muscle memory.
-- All keys below are free in the default Omarchy binding set.
-- Hyprland 0.56+ Lua config: use hl.dsp.* dispatchers, not "hyprctl dispatch ..." strings.

-- ── Focus (ALT + i/j/k/l) ──────────────────────────────────────────────────
o.bind("ALT + J", "Focus left",  hl.dsp.focus({ direction = "l" }))
o.bind("ALT + K", "Focus down",  hl.dsp.focus({ direction = "d" }))
o.bind("ALT + I", "Focus up",    hl.dsp.focus({ direction = "u" }))
o.bind("ALT + L", "Focus right", hl.dsp.focus({ direction = "r" }))

-- ── Move window (ALT + SHIFT + i/j/k/l) ────────────────────────────────────
o.bind("ALT + SHIFT + J", "Move window left",  hl.dsp.window.move({ direction = "l" }))
o.bind("ALT + SHIFT + K", "Move window down",  hl.dsp.window.move({ direction = "d" }))
o.bind("ALT + SHIFT + I", "Move window up",    hl.dsp.window.move({ direction = "u" }))
o.bind("ALT + SHIFT + L", "Move window right", hl.dsp.window.move({ direction = "r" }))

-- ── Resize (ALT + - / =) ────────────────────────────────────────────────────
o.bind("ALT + MINUS", "Resize shrink", hl.dsp.window.resize({ x = -50, y = 0, relative = true }))
o.bind("ALT + EQUAL", "Resize grow",   hl.dsp.window.resize({ x = 50, y = 0, relative = true }))

-- ── Toggle float / split ────────────────────────────────────────────────────
o.bind("ALT + SLASH", "Toggle float", hl.dsp.window.float({ action = "toggle" }))
o.bind("ALT + COMMA", "Toggle split", hl.dsp.layout("togglesplit"))

-- ── Workspaces (ALT + q/w/e/r/t, a/s/d/f/g) ────────────────────────────────
-- ── Move window to workspace (ALT + SHIFT + same keys) ─────────────────────
-- Omarchy gives every monitor its own workspaces 1-10 (laptop = ids 1-10, the
-- external HKC = ids 11-20; see $OMARCHY_PATH/default/hypr/monitor-workspaces.lua),
-- so a plain "workspace 6" would land on the laptop's block. Each key therefore
-- names a (monitor, slot) pair, mirroring the AeroSpace layout: main screen gets
-- 1-4 and 6-9, the laptop gets 5 and 10. With the external screen unplugged the
-- keys fall back to the same slot on whatever monitor is focused.
local MAIN, LAPTOP = "HDMI-A-1", "eDP-1"
local workspace_keys = {
  { "Q", MAIN, 1 }, { "W", MAIN, 2 }, { "E", MAIN, 3 }, { "R", MAIN, 4 }, { "T", LAPTOP, 5 },
  { "A", MAIN, 6 }, { "S", MAIN, 7 }, { "D", MAIN, 8 }, { "F", MAIN, 9 }, { "G", LAPTOP, 10 },
}

local function monitor_or_focused(name)
  return hl.get_monitor(name) and name or nil
end

for _, entry in ipairs(workspace_keys) do
  local key, monitor, slot = entry[1], entry[2], entry[3]
  local label = "Workspace " .. slot

  o.bind("ALT + " .. key, label, function()
    hl.dispatch(o.workspaces.focus(slot, monitor_or_focused(monitor)))
  end)

  o.bind("ALT + SHIFT + " .. key, "Move to " .. label, function()
    local window = hl.get_active_window()
    local target = hl.get_monitor(monitor) or hl.get_active_monitor()
    if not window or not target then
      return
    end
    local id = o.workspaces.workspace_id(target, slot)
    hl.dispatch(hl.dsp.window.move({ workspace = tostring(id), follow = true, window = "address:" .. window.address }))
  end)
end

-- ── Terminal: Herdr (SUPER + RETURN) ────────────────────────────────────────
-- One window, like Rex on macOS: focus it if it's open, else start it. New sessions and
-- tabs are made inside it (Ctrl-Space, Ctrl-B c). Omarchy's own terminal launches (TUIs,
-- "open in terminal") still use xdg-terminal-exec.
local function herdr()
  for _, window in ipairs(hl.get_windows()) do
    if window.class == "herdr-app" then
      hl.dispatch(hl.dsp.focus({ window = "address:" .. window.address }))
      return
    end
  end
  hl.exec_cmd("uwsm-app -- " .. os.getenv("HOME") .. "/.local/bin/herdr-app")
end
o.bind_commands[herdr] = "herdr-app"
o.rebind("SUPER + RETURN", "Terminal (Herdr)", herdr)
