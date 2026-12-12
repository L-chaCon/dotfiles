-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- List current monitors and supported resolutions with: hyprctl monitors all

local omarchy_gdk_scale = 1
local fallback_scale = "auto"
local external_scale = 1.25 -- 27" 1080p: 1x makes text tiny; 1.25 = 1536x864 logical
local laptop_scale = 1.5

hl.env("GDK_SCALE", tostring(omarchy_gdk_scale))

-- Fallback for any monitor not configured explicitly below (keeps the
-- laptop-only setup working when nothing is plugged in: all workspaces land
-- on eDP-1 automatically).
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = fallback_scale })

-- Physical layout: external HKC (HDMI-A-1) is the MAIN screen on the LEFT,
-- laptop (eDP-1) sits to its RIGHT, starting where the external's logical width ends.
local external_width = math.floor(1920 / external_scale)
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@60", position = "0x0", scale = external_scale })
hl.monitor({ output = "eDP-1",    mode = "1920x1080@60", position = external_width .. "x0", scale = laptop_scale })

-- Workspace-to-monitor assignment: Omarchy now gives each monitor its own
-- workspaces 1-10 (default/hypr/monitor-workspaces.lua), so global workspace
-- rules here would fight it. The ALT keys in bindings.lua pick the monitor instead.
