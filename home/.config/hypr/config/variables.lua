-- Hyprland default apps

TERMINAL     = "kitty"
FILE_MANAGER = "dolphin"
BROWSER      = "google-chrome-stable"
EDITOR       = "gnome-text-editor --new-window"
CALCULATOR   = "gnome-calculator"

-- Monitors, identified by description rather than connector so they survive
-- DP port/dock changes. List them with `hyprctl monitors all`.
MONITOR1 = "desc:LG Electronics LG HDR 4K 0x00010266"      -- LG 4K, centre, main
MONITOR2 = "desc:Eizo Nanao Corporation EV2436W 64956095" -- Eizo, portrait, left
MONITOR3 = "desc:BOE 0x0928"                              -- built-in laptop panel
PRIMARY_MONITOR = MONITOR1

MONITOR4 = "desc:Eizo Nanao Corporation EV2436W 22318093"
MONITOR5 = "desc:Eizo Nanao Corporation EV2436W 25790015"

-- Workspaces
NUM_WPM = 3 -- Number of workspaces per monitor (Max 10)
NUM_WORKSPACES = 9 -- Total across all monitors, used by the absolute binds
