-- chaCon custom window rules
-- Assign apps to a default workspace on open. You can still move them freely
-- afterward with your ALT keybindings.

-- Workspaces are per monitor (main screen slot 6 = id 16 while it's plugged
-- in), and the id depends on which monitors exist when the window opens, so a
-- static o.window workspace rule (resolved once at config load, possibly
-- before the monitors appear) lands in the wrong block. Place them on open.
local home_slots = { ["herdr-app"] = 6, ["zen"] = 7 }

hl.on("window.open", function(window)
  local slot = window and home_slots[window.class]
  if not slot then
    return
  end
  local monitor = hl.get_monitor("HDMI-A-1") or hl.get_active_monitor()
  if not monitor then
    return
  end
  local id = o.workspaces.workspace_id(monitor, slot)
  hl.dispatch(hl.dsp.window.move({ workspace = tostring(id), follow = true, window = "address:" .. window.address }))
end)

-- Herdr is the terminal: the tag gives it Omarchy's terminal handling, most importantly
-- SUPER+C/V as Ctrl+Shift+C/V (copy/paste) rather than Ctrl+C/V (interrupt the program).
o.window("^(herdr-app)$", { tag = "+terminal" })
