-- HyprEmoji Configuration

-- Keybind to open hypremoji
hl.bind("SUPER + period", hl.dsp.exec_cmd("pgrep -x hypremoji >/dev/null && pkill -x hypremoji || hypremoji"))


-- Window rules for HyprEmoji
hl.window_rule({
    match = { title = "^(HyprEmoji)$" },
    float = true,
    --move  = {"cursor_x-(window_w*0.5)", "cursor_y-(window_h*0.05)"},
    move = {"screen_w*0.5-window_w*0.5", "screen_h*0.5-window_h*0.5"},
    size  = {380, 375},
})
