-- Voxtype speech-to-text (German + English, Whisper on the NVIDIA dGPU)
-- SUPER + R          hold to talk, release to transcribe and type
-- SUPER + SHIFT + R  toggle: press to start, press again to stop
-- F12                escape the suppress submap if voxtype crashes while typing

hl.bind("SUPER + R", hl.dsp.exec_cmd("voxtype record start"))
hl.bind("SUPER + R", hl.dsp.exec_cmd("voxtype record stop"), { release = true })
hl.bind("SUPER + SHIFT + R", hl.dsp.exec_cmd("voxtype record toggle"))

-- voxtype switches into this submap while it types (pre/post_output_command in
-- ~/.config/voxtype/config.toml). A still-held SUPER/CTRL/ALT would otherwise turn
-- typed letters into shortcuts. Don't bind Escape here, it breaks wtype.
hl.define_submap("voxtype_suppress", function()
    for _, key in ipairs({ "SUPER_L", "SUPER_R", "Control_L", "Control_R", "Alt_L", "Alt_R", "Shift_L", "Shift_R" }) do
        hl.bind(key, hl.dsp.exec_cmd("true"))
    end
    hl.bind("F12", hl.dsp.submap("reset"))
end)
