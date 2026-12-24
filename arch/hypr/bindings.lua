-- Keep only your personal keybinding overrides here. Add new bindings or
-- unbind defaults before replacing them.
-- See current bindings and descriptions:
--   omarchy menu keybindings --print
-- To disable every Omarchy default binding, set this in
-- ~/.config/hypr/hyprland.lua before require("default.hypr.omarchy"), then add
-- only the bindings you want below:
--   omarchy_default_bindings = false
-- To disable all preinstalled app/webapp bindings, set:
--   omarchy_preinstalled_bindings = false

o.bind("SUPER + E", "File manager", "setsid uwsm-app -- nautilus-macos --new-window")

-- Change an existing binding by unbinding it first, then binding the key again.
-- This example changes SUPER+SPACE from the launcher to the Omarchy root menu.
-- hl.unbind("SUPER + SPACE")
-- o.bind("SUPER + SPACE", "Omarchy menu", "omarchy-menu toggle root")

-- Disable a default binding without replacing it.
-- hl.unbind("SUPER + SHIFT + B")

-- Claude Desktop profiles (replaces Universal copy and Calendar)
hl.unbind("SUPER + C")
o.bind("SUPER + C", "Claude", "claude-profile-focus")
hl.unbind("SUPER + SHIFT + C")
o.bind("SUPER + SHIFT + C", "Claude (work)", "claude-profile-focus work")

-- SUPER+O: float the focused window with a margin around it, or tile it back (was: pop out, float & pin)
hl.unbind("SUPER + O")
o.bind("SUPER + O", "Toggle floating with gaps", "hypr-float-gapped")

-- Remove monitor scaling up/down
hl.unbind("SUPER + SLASH")
hl.unbind("SUPER + ALT + SLASH")

-- Waguri, the assistant chat (guilhermerisu.waguri plugin)
o.bind("SUPER + SLASH", "Waguri", "omarchy-shell shell toggle guilhermerisu.waguri '{}'")

-- Dashboard app (guilhermerisu.dashboard plugin): moved off SUPER+SLASH when Waguri took it
o.bind("SUPER + ALT + SLASH", "Dashboard", "omarchy-shell shell toggle guilhermerisu.dashboard '{}'")
