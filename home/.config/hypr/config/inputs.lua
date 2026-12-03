-- Input configuration

-- Global block applies to mice; built-in devices are overridden per-device below.
hl.config({
	input = {
		sensitivity = -0.3,
		accel_profile = "flat",
		scroll_factor = 1.0,
		kb_layout = "de",
		-- Without this, ` ^ and ' are dead keys: they wait for a second character
		-- to compose accents, so a markdown fence stacks instead of typing ```.
		kb_variant = "nodeadkeys",
		numlock_by_default = true,
		touchpad = {
            natural_scroll = true,
            tap_to_click = true,
            disable_while_typing = true,
            clickfinger_behavior = false,
        },
	},
    -- Uncomment the section below to enable software cursors; this can help with cursor display or behavior issues
    -- cursor = {
    --     no_hardware_cursors = 1,
    -- },
})

-- Per-device overrides. Run `hyprctl devices` to list names.

-- Built-in Synaptics touchpad
hl.device({
	name = "ven_06cb:00-06cb:ce65-touchpad",
	sensitivity = -0.1,
	accel_profile = "adaptive",
	natural_scroll = true,
	tap_to_click = true,
	disable_while_typing = true,
	scroll_factor = 0.5,
})

-- Trackpoint: the "mouse" half of the same Synaptics device
hl.device({
	name = "ven_06cb:00-06cb:ce65-mouse",
	sensitivity = -0.2,
	accel_profile = "flat",
	natural_scroll = false,
	scroll_factor = 1,
})

hl.gesture({ fingers = 4, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 3, direction = "down",       action = "close" })
hl.gesture({ fingers = 3, direction = "up",         action = "fullscreen" })
hl.gesture({ fingers = 3, direction = "left",       action = "float" })
