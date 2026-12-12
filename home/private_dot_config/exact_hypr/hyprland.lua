
-----------------------------
--- ENVIRONMENT VARIABLES ---
-----------------------------

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

----------------
--- MONITORS ---
----------------

-- hl.monitor({ output = "desc:BNQ BenQ EX3501R 9CJ00012019", mode = "preferred", position = "auto", scale = 1.0 })
hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto", scale = 1.0 })
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

-- Reserve space for eww bar
-- hl.monitor({ output = "", reserved_area = { top = 0, bottom = 40, left = 0, right = 0 } })

-----------------
--- AUTOSTART ---
-----------------

hl.on("hyprland.start", function()
    -- Hyprland Plugin Manager
    hl.exec_cmd("hyprpm reload -n")
    -- Screen sharing
    -- https://gist.github.com/brunoanc/2dea6ddf6974ba4e5d26c3139ffb7580#install-pipewire-and-friends
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE")
    -- Clipboard
    hl.exec_cmd("wl-paste --watch cliphist store")
    -- USB Automounter
    hl.exec_cmd("udiskie &")
    -- Wallpaper
    hl.exec_cmd("hyprpaper")
    -- Eww
    hl.exec_cmd("sh ~/.config/hypr/scripts/launch_eww_bar.sh")
    -- Notification Daemon
    hl.exec_cmd("swaync")
    -- On monitor connect/disconnect
    hl.exec_cmd("sh ~/.config/hypr/scripts/handle_monitor_connect.sh")
    -- Polkit Agent
    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
end)

------------------------------
--- WINDOWS AND WORKSPACES ---
------------------------------

hl.on("hyprland.start", function()
    hl.exec_cmd("~/.config/hypr/scripts/float_dynamic_windows.sh")
end)

hl.window_rule({ match = { class = "(.*)" }, suppress_event = "maximize" }) -- You'll probably like this.
-- Desktop Utilities
hl.window_rule({ match = { class = "blueman-manager" }, float = true })
hl.window_rule({ match = { title = "overskride" }, float = true })
hl.window_rule({ match = { class = "cpupower-gui" }, float = true })
hl.window_rule({ match = { class = "org.pulseaudio.pavucontrol" }, float = true })
hl.window_rule({ match = { class = "nm-connection-editor" }, float = true })
-- Applications
hl.window_rule({ match = { title = "(Extension:)(.*)$" }, float = true }) -- Firefox extensions
hl.window_rule({ match = { class = "Zotero", title = "Progress" }, float = true })

-- Browser Picture in Picture
hl.window_rule({ match = { title = "Picture-in-Picture" }, float = true })
hl.window_rule({ match = { title = "Picture-in-Picture" }, pin = true })
hl.window_rule({ match = { title = "Picture-in-Picture" }, move = "69.5% 4%" })

-- OpenWhispr dictation popup (class open-whispr, title "Voice Recorder")
-- 1) Don't blur the overlay. 2) Pin it so the bubble follows onto every
--    workspace (like the bar) instead of staying on the one it opened on.
-- 3) Lift it above the full-width bottom bar, which sits on the layer-shell
--    top layer and would otherwise cover it.
hl.window_rule({ match = { title = "Voice Recorder" }, no_blur = true })
hl.window_rule({ match = { title = "Voice Recorder" }, pin = true })
hl.window_rule({ match = { title = "Voice Recorder" }, move = "(monitor_w-window_w)/2 monitor_h-window_h-70" })

-- Layer rules (widgets)
hl.layer_rule({ match = { namespace = "quitlox-bar" }, ignore_alpha = 0 })
hl.layer_rule({ match = { namespace = "gtk-layer-shell" }, ignore_alpha = 0 })
hl.layer_rule({ match = { namespace = "quitlox-bar" }, blur = true })
hl.layer_rule({ match = { namespace = "astal-bar" }, ignore_alpha = 0 })
hl.layer_rule({ match = { namespace = "astal-bar" }, blur = true })

------------------------------
--- IMPORTS                ---
------------------------------

require("hyprland.input")
require("hyprland.keybindings")
require("hyprland.style")
