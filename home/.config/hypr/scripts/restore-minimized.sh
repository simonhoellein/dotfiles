#!/usr/bin/env bash
# Pick a window from special:minimized (SUPER+H) and bring it back to the current workspace.
set -euo pipefail

# Picker look: "github" (~/.config/fuzzel/fuzzel.ini) or "minimal" (~/.config/fuzzel/minimal.ini)
THEME=${RESTORE_THEME:-minimal}

app_dirs=(~/.local/share/applications /usr/share/applications /var/lib/flatpak/exports/share/applications ~/.local/share/flatpak/exports/share/applications)

# Prints "<icon>\t<name>" from the .desktop file matching a window class.
desktop_info() {
    local class=$1 file=""
    for d in "${app_dirs[@]}"; do
        [[ -d $d ]] || continue
        file=$(find "$d" -maxdepth 1 -iname "$class.desktop" -print -quit)
        [[ -n $file ]] || file=$(grep -lisx "StartupWMClass=$class" "$d"/*.desktop 2>/dev/null | head -1) || true
        [[ -n $file ]] && break
    done
    local icon="" name=""
    if [[ -n $file ]]; then
        icon=$(grep -m1 '^Icon=' "$file" | cut -d= -f2-)
        name=$(grep -m1 '^Name=' "$file" | cut -d= -f2-)
    fi
    printf '%s\t%s\n' "${icon:-${class,,}}" "${name:-$class}"
}

mapfile -t windows < <(hyprctl clients -j | jq -r '.[] | select(.workspace.name == "special:minimized") | [.address, .class, .title, .pid, .xwayland] | @tsv')

if (( ${#windows[@]} == 0 )); then
    notify-send -t 1500 -i window-minimize "Keine minimierten Fenster"
    exit 0
fi

if ! command -v fuzzel >/dev/null; then
    notify-send "fuzzel fehlt" "sudo pacman -S fuzzel"
    exit 1
fi

entries() {
    local addr class title pid xw icon name
    for w in "${windows[@]}"; do
        IFS=$'\t' read -r addr class title pid xw <<<"$w"
        IFS=$'\t' read -r icon name < <(desktop_info "$class")
        title=${title% - "$name"}
        title=${title% — "$name"}
        if [[ $THEME == hacker ]]; then
            local proc=${class##*.}
            # Chrome PWAs have classes like chrome-<appid>-Default; use the app name instead
            [[ $class == chrome-*-* ]] && { proc=${name% (PWA)}; proc=${proc// /-}; }
            printf '%-7s %-6s %-16.16s %s\n' "$pid" "$([[ $xw == true ]] && echo x11 || echo wl)" "${proc,,}" "$title"
        else
            [[ $title == "$name" || -z $title ]] && label=$name || label="$name  ·  $title"
            printf '%s\0icon\x1f%s,%s,application-x-executable\n' "$label" "$icon" "${class,,}"
        fi
    done
}

n=${#windows[@]}
if [[ $THEME == minimal ]]; then
    fuzzel_args=(--config "$HOME/.config/fuzzel/minimal.ini"
        --mesg "$(printf '[ %s@%s ]─[ special:minimized ]─[ %d procs ]\n%-7s %-6s %-16s %s' \
            "$USER" "$(uname -n)" "$n" PID PROTO PROCESS TITLE)")
else
    fuzzel_args=(--mesg "󰖰  Minimierte Fenster ($n)" --placeholder "Fenster suchen…")
fi

idx=$(entries | fuzzel --dmenu --index --minimal-lines "${fuzzel_args[@]}") || exit 0
addr=$(cut -f1 <<<"${windows[idx]}")
ws=$(hyprctl activeworkspace -j | jq -r .id)

hyprctl dispatch "hl.dsp.window.move({ workspace = $ws, window = \"address:$addr\" })" >/dev/null
hyprctl dispatch "hl.dsp.focus({ window = \"address:$addr\" })" >/dev/null
