#!/usr/bin/env bash

handle() {
    case $1 in
    windowtitle\>\>*)
        # Extract the window ID from the line
        window_id=${1#*>>}

        # Fetch the list of windows and parse it using jq to find the window by its decimal ID
        window_info=$(hyprctl clients -j | jq --arg id "0x$window_id" '.[] | select(.address == ($id))')

        # Extract the title from the window info
        window_title=$(echo "$window_info" | jq '.title')

        # Check if the title matches the characteristics of the Bitwarden popup window
        if [[ "$window_title" == *"(Bitwarden - Free Password Manager) - Bitwarden"* ]]; then

            window="address:0x$window_id"
            monitor_id=$(echo "$window_info" | jq '.monitor')

            # Size 20% x 40% at 40% x 30% of the window's monitor, in logical pixels
            read -r x y w h <<< "$(hyprctl monitors -j | jq -r --argjson id "$monitor_id" '
                .[] | select(.id == $id) | (.width / .scale) as $mw | (.height / .scale) as $mh
                | [.x + $mw * 0.4, .y + $mh * 0.3, $mw * 0.2, $mh * 0.4] | map(round) | join(" ")')"

            hyprctl dispatch "hl.dsp.window.float({ window = \"$window\", action = \"enable\" })"
            hyprctl dispatch "hl.dsp.window.resize({ window = \"$window\", x = $w, y = $h })"
            hyprctl dispatch "hl.dsp.window.move({ window = \"$window\", x = $x, y = $y })"
        fi
        ;;
    esac
}

# Listen to the Hyprland socket for events and process each line with the handle function
socat -U - "UNIX-CONNECT:$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock" | while read -r line; do handle "$line"; done
