-- Change the default Omarchy look'n'feel.
-- https://wiki.hypr.land/Configuring/Basics/Variables/#general
hl.config({
	general = {
		-- No gaps between windows or borders.
		gaps_in = 3,
		gaps_out = 0,
		border_size = 0,

		-- Change to niri-like side-scrolling layout.
		-- layout = "scrolling",
	},
})

-- https://wiki.hypr.land/Configuring/Basics/Variables/#decoration
hl.config({
	decoration = {
		-- Use round window corners.
		-- rounding = 8,

		active_opacity = 2.0,
		inactive_opacity = 2.0,
		fullscreen_opacity = 2.0,

		-- Dim unfocused windows (0.0 = no dim, 1.0 = fully dimmed).
		-- dim_inactive = true,
		-- dim_strength = 0.15,

		-- Frosted-glass blur (light enough to keep shapes visible) behind transparent windows (e.g. Ghostty).
		blur = {
			enabled = true,
			size = 5,
			passes = 2,
			noise = 0.0,
			contrast = 1.15,
			brightness = 1.1,
			vibrancy = 0.8,
			new_optimizations = true,
			xray = false,
		},
	},
})

-- Ghostty handles its own transparency (background-opacity) so text stays crisp.

-- Square corners, no border for Ghostty.
hl.window_rule({ match = { class = "com.mitchellh.ghostty" }, rounding = 0, border_size = 0 })

-- Rounded corners on any floating window (e.g. SUPER+O). Comes after the Ghostty rule so it wins
-- while floating; rounding is a dynamic effect, so tiling the window again squares it back.
hl.window_rule({ match = { float = true }, rounding = 20 })

-- https://wiki.hypr.land/Configuring/Basics/Variables/#animations
hl.config({
	animations = {
		-- Disable all animations.
		-- enabled = false,
	},
})

-- https://wiki.hypr.land/Configuring/Basics/Variables/#layout
hl.config({
	layout = {
		-- Avoid overly wide single-window layouts on wide screens.
		-- single_window_aspect_ratio = { 1, 1 },
	},
})

-- Opt another application in to Omarchy's standard transparency.
-- Find its class with: hyprctl clients
-- o.transparent_window("my-app")
-- o.transparent_window("my-app", "0.9 0.85") -- Custom active/inactive opacity.
