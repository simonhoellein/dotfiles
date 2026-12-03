-- Monitor wiki https://wiki.hypr.land/Configuring/Basics/Monitors/
-- Example: output can be found with hyprctl monitors. Edit variables.lua for the monitor outputs instead of here directly
-- hl.monitor({
--     output    = "MONITOR1",
--     mode      = "1920x1080@60",
--     position  = "0x0",
--     scale     = "1",
-- })

-- Hyprland snaps scales to whole-pixel logical sizes; the steps available here are
-- 1.5 (2560x1440), 1.3333334 (2880x1620), 1.25 (3072x1728), 1.2 (3200x1800).
hl.monitor({ output = MONITOR1, mode = "3840x2160", position = "0x0", scale = 1.3333334, })
hl.monitor({ output = MONITOR2, mode = "1920x1200", position = "auto-center-left", scale = 1, transform = 1, })

 hl.monitor({ output = MONITOR3, mode = "1920x1080", position = "auto-center-right", scale = 1, })

--hl.monitor({ output = MONITOR3, mode = "1920x1080", position = "auto-center-left", scale = 1, })
hl.monitor({ output = MONITOR4, mode = "1920x1200", position = "0x0", scale = 1, })
hl.monitor({ output = MONITOR5, mode = "1920x1200", position = "auto-center-right", scale = 1, })
