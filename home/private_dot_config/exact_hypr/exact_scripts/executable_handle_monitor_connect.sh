#!/bin/sh

reload_eww_bar() {
    # Reload the eww bar
    sh ~/.config/hypr/scripts/launch_eww_bar.sh
}

handle() {
    case $1 in 
        monitoradded*)
            hyprctl dispatch "hl.dsp.workspace.move({ workspace = 2, monitor = 1 })"
            hyprctl dispatch "hl.dsp.workspace.move({ workspace = 3, monitor = 1 })"
            hyprctl dispatch "hl.dsp.workspace.move({ workspace = 4, monitor = 1 })"
            hyprctl dispatch "hl.dsp.workspace.move({ workspace = 5, monitor = 1 })"
            hyprctl dispatch "hl.dsp.workspace.move({ workspace = 6, monitor = 1 })"
            hyprctl dispatch "hl.dsp.workspace.move({ workspace = 7, monitor = 1 })"
            hyprctl dispatch "hl.dsp.workspace.move({ workspace = 8, monitor = 1 })"
            hyprctl dispatch "hl.dsp.workspace.move({ workspace = 9, monitor = 1 })"
            
            # Reload eww bar when a monitor is added
            reload_eww_bar
            ;;
        monitorremoved*)
            # Check if only one monitor remains and it's disabled
            # If so, re-enable the built-in monitor (eDP-1)
            if [ "$(hyprctl monitors | grep -c "Monitor")" -eq 0 ]; then
                hyprctl eval 'hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto", scale = 1 })'
            fi
            
            # Reload eww bar when a monitor is removed
            reload_eww_bar
            ;;
    esac
}

socat - "UNIX-CONNECT:$XDG_RUNTIME_DIR/hypr/${HYPRLAND_INSTANCE_SIGNATURE}/.socket2.sock" | while read -r line; do handle "$line"; done
