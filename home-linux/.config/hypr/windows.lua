-- chaCon custom window rules
-- Assign apps to a default workspace on open. You can still move them freely
-- afterward with your ALT keybindings.

o.window("^(herdr-app)$", { workspace = "6" })                   -- Herdr    -> workspace 6
-- Herdr is the terminal: the tag gives it Omarchy's terminal handling, most importantly
-- SUPER+C/V as Ctrl+Shift+C/V (copy/paste) rather than Ctrl+C/V (interrupt the program).
o.window("^(herdr-app)$", { tag = "+terminal" })
o.window("^(zen)$", { workspace = "7" })                          -- Zen      -> workspace 7
