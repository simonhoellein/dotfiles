-- Auto-start config
-- if you dont use UWSM add your auto start programs here, otherwise use XDG autostart https://wiki.archlinux.org/title/XDG_Autostart

hl.on("hyprland.start", function ()
    hl.exec_cmd("dbus-update-activation-environment --systemd --all")
    -- Noctalia erkennt die Lua-Config nur einmal beim Start via `hyprctl -j status`.
    -- Antwortet Hyprland nicht binnen 500 ms, nutzt es dauerhaft die alte Dispatch-Syntax
    -- und Workspace-Klicks in der Bar schlagen still fehl (noctalia-dev/noctalia#4890).
    hl.exec_cmd("for i in $(seq 1 40); do timeout 0.3 hyprctl -j status >/dev/null 2>&1 && break; sleep 0.25; done; noctalia")
    hl.exec_cmd("xhost +SI:localuser:root")
end)
