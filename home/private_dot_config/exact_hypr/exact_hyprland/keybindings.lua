--------------------
--- KEYBINDINGSS ---
--------------------

local mainMod = "SUPER"

-- hy3 is loaded by `hyprpm reload` after the config is first parsed, so its
-- dispatchers are looked up when a bind fires instead of when it is defined.
local function hy3(dispatcher, ...)
    local args = { ... }
    return function()
        hl.dispatch(hl.plugin.hy3[dispatcher](table.unpack(args)))
    end
end

-- +- Applications -----------------------------------------+
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd("kitty --single-instance"))
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.window.close())
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.exit())
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("wofi --show drun"))
hl.bind(mainMod .. " + SHIFT + r", hl.dsp.exec_cmd("sh ~/.config/hypr/scripts/launch_eww_bar.sh"))

-- Application Launcher
hl.bind(mainMod .. " + O", hl.dsp.submap("applications"))
hl.define_submap("applications", function()
    hl.bind("n", hl.dsp.exec_cmd("neovide"), { repeating = true })
    hl.bind("n", hl.dsp.submap("reset"), { repeating = true })
    hl.bind("f", hl.dsp.exec_cmd("firefox"), { repeating = true })
    hl.bind("f", hl.dsp.submap("reset"), { repeating = true })
    hl.bind("e", hl.dsp.exec_cmd("dolphin"), { repeating = true })
    hl.bind("e", hl.dsp.submap("reset"), { repeating = true })
    hl.bind("t", hl.dsp.exec_cmd("thunderbird"), { repeating = true })
    hl.bind("t", hl.dsp.submap("reset"), { repeating = true })
    hl.bind("b", hl.dsp.exec_cmd("blueman-manager"), { repeating = true })
    hl.bind("b", hl.dsp.submap("reset"), { repeating = true })
    hl.bind("m", hl.dsp.exec_cmd("pavucontrol"), { repeating = true })
    hl.bind("m", hl.dsp.submap("reset"), { repeating = true })
    hl.bind("escape", hl.dsp.submap("reset"))
    hl.bind("catchall", hl.dsp.submap("reset"))
end)

-- Alternative mappings
hl.bind(mainMod .. " + CTRL + b", hl.dsp.exec_cmd("blueman-manager"))
hl.bind(mainMod .. " + CTRL + m", hl.dsp.exec_cmd("blueman-manager"))

-- +- Power Menu -------------------------------------------+
hl.bind(mainMod .. " + 0", hl.dsp.submap("powermenu"))
hl.define_submap("powermenu", function()
    hl.bind("h", hl.dsp.exec_cmd("systemctl hibernate"), { repeating = true })
    hl.bind("h", hl.dsp.submap("reset"), { repeating = true })
    hl.bind("s", hl.dsp.exec_cmd("systemctl poweroff"), { repeating = true })
    hl.bind("s", hl.dsp.submap("reset"), { repeating = true })
    hl.bind("SHIFT + s", hl.dsp.exec_cmd("systemctl suspend"), { repeating = true })
    hl.bind("SHIFT + s", hl.dsp.submap("reset"), { repeating = true })
    hl.bind("r", hl.dsp.exec_cmd("systemctl reboot"), { repeating = true })
    hl.bind("r", hl.dsp.submap("reset"), { repeating = true })
    hl.bind("l", hl.dsp.exec_cmd("hyprlock"), { repeating = true })
    hl.bind("l", hl.dsp.submap("reset"), { repeating = true })
    hl.bind("escape", hl.dsp.submap("reset"))
    hl.bind("catchall", hl.dsp.submap("reset"))
end)

-- +- Windows: Move ----------------------------------------+
hl.bind(mainMod .. " + h", hy3("move_focus", "l"))
hl.bind(mainMod .. " + l", hy3("move_focus", "r"))
hl.bind(mainMod .. " + k", hy3("move_focus", "u"))
hl.bind(mainMod .. " + j", hy3("move_focus", "d"))

hl.bind(mainMod .. " + SHIFT + h", hy3("move_window", "l"))
hl.bind(mainMod .. " + SHIFT + l", hy3("move_window", "r"))
hl.bind(mainMod .. " + SHIFT + k", hy3("move_window", "u"))
hl.bind(mainMod .. " + SHIFT + j", hy3("move_window", "d"))

-- +- Windows: Resize --------------------------------------+
hl.bind(mainMod .. " + R", hl.dsp.submap("resize"))
hl.define_submap("resize", function()
    hl.bind("l", hl.dsp.window.resize({ x = 100, y = 0, relative = true }), { repeating = true })
    hl.bind("h", hl.dsp.window.resize({ x = -100, y = 0, relative = true }), { repeating = true })
    hl.bind("k", hl.dsp.window.resize({ x = 0, y = -100, relative = true }), { repeating = true })
    hl.bind("j", hl.dsp.window.resize({ x = 0, y = 100, relative = true }), { repeating = true })
    hl.bind("escape", hl.dsp.submap("reset"))
    hl.bind("catchall", hl.dsp.submap("reset"))
end)

-- +- Windows: Splits --------------------------------------+
hl.bind(mainMod .. " + v", hy3("make_group", "v", { ephemeral = true }))
hl.bind(mainMod .. " + b", hy3("make_group", "h", { ephemeral = true }))
hl.bind(mainMod .. " + a", hy3("change_focus", "raise"))

hl.bind(mainMod .. " + s", hy3("change_group", "tab"))
hl.bind(mainMod .. " + w", hy3("change_group", "tab"))
hl.bind(mainMod .. " + e", hy3("change_group", "untab"))

-- +- Windows: Other ---------------------------------------+
hl.bind(mainMod .. " + f", hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + SHIFT + s", hl.dsp.window.pin())
hl.bind(mainMod .. " + SHIFT + Space", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + Space", hl.dsp.window.cycle_next()) -- TODO: i3: toggle between floating and non-floating windows

-- +- Workspaces: Switch -----------------------------------+
hl.bind(mainMod .. " + 1", hl.dsp.exec_cmd("/home/quitlox/.config/hypr/scripts/switch_workspace.sh 1"))
hl.bind(mainMod .. " + 2", hl.dsp.exec_cmd("/home/quitlox/.config/hypr/scripts/switch_workspace.sh 2"))
hl.bind(mainMod .. " + 3", hl.dsp.exec_cmd("/home/quitlox/.config/hypr/scripts/switch_workspace.sh 3"))
hl.bind(mainMod .. " + 4", hl.dsp.exec_cmd("/home/quitlox/.config/hypr/scripts/switch_workspace.sh 4"))
hl.bind(mainMod .. " + 5", hl.dsp.exec_cmd("/home/quitlox/.config/hypr/scripts/switch_workspace.sh 5"))
hl.bind(mainMod .. " + 6", hl.dsp.exec_cmd("/home/quitlox/.config/hypr/scripts/switch_workspace.sh 6"))
hl.bind(mainMod .. " + 7", hl.dsp.exec_cmd("/home/quitlox/.config/hypr/scripts/switch_workspace.sh 7"))
hl.bind(mainMod .. " + 8", hl.dsp.exec_cmd("/home/quitlox/.config/hypr/scripts/switch_workspace.sh 8"))
hl.bind(mainMod .. " + 9", hl.dsp.exec_cmd("/home/quitlox/.config/hypr/scripts/switch_workspace.sh 9"))
-- Disabled: mainMod + 0 opens the power menu, and Lua binds on the same key would both fire.
-- hl.bind(mainMod .. " + 0", hl.dsp.exec_cmd("/home/quitlox/.config/hypr/scripts/switch_workspace.sh 10"))

-- +- Workspaces: Move -------------------------------------+
hl.bind(mainMod .. " + SHIFT + 1", hl.dsp.exec_cmd("/home/quitlox/.config/hypr/scripts/move_to_workspace.sh 1"))
hl.bind(mainMod .. " + SHIFT + 2", hl.dsp.exec_cmd("/home/quitlox/.config/hypr/scripts/move_to_workspace.sh 2"))
hl.bind(mainMod .. " + SHIFT + 3", hl.dsp.exec_cmd("/home/quitlox/.config/hypr/scripts/move_to_workspace.sh 3"))
hl.bind(mainMod .. " + SHIFT + 4", hl.dsp.exec_cmd("/home/quitlox/.config/hypr/scripts/move_to_workspace.sh 4"))
hl.bind(mainMod .. " + SHIFT + 5", hl.dsp.exec_cmd("/home/quitlox/.config/hypr/scripts/move_to_workspace.sh 5"))
hl.bind(mainMod .. " + SHIFT + 6", hl.dsp.exec_cmd("/home/quitlox/.config/hypr/scripts/move_to_workspace.sh 6"))
hl.bind(mainMod .. " + SHIFT + 7", hl.dsp.exec_cmd("/home/quitlox/.config/hypr/scripts/move_to_workspace.sh 7"))
hl.bind(mainMod .. " + SHIFT + 8", hl.dsp.exec_cmd("/home/quitlox/.config/hypr/scripts/move_to_workspace.sh 8"))
hl.bind(mainMod .. " + SHIFT + 9", hl.dsp.exec_cmd("/home/quitlox/.config/hypr/scripts/move_to_workspace.sh 9"))
hl.bind(mainMod .. " + SHIFT + 0", hl.dsp.exec_cmd("/home/quitlox/.config/hypr/scripts/move_to_workspace.sh 10"))

-- +- Workspaces: Other ------------------------------------+
-- Example special workspace (scratchpad)
-- hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
-- hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- +- Mouse ------------------------------------------------+
-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- +- Media ------------------------------------------------+
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
-- Requires playerctl
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })

-- +- Brightness -------------------------------------------+
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl --exponent=3 s +10%"))
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl --exponent=3 s 10%-"))
--hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd([[eww update var-brightness-percent=$(brightnessctl -m | awk -F, '{ print $4 }' | tr -d '%')]]))
--hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd([[eww update var-brightness-percent=$(brightnessctl -m | awk -F, '{ print $4 }' | tr -d '%')]]))

-- +- Screenshot -------------------------------------------+
-- PrintScreen for full screen screenshot
hl.bind("Print", hl.dsp.exec_cmd([[mkdir -p ~/Pictures/Screenshots && FILENAME=~/Pictures/Screenshots/screenshot-$(date +'%Y-%m-%d-%H-%M-%S').png && grim "$FILENAME" && wl-copy < "$FILENAME" && notify-send "Screenshot Saved" "Full screen screenshot saved to $FILENAME and copied to clipboard."]]))

-- Shift+PrintScreen for selected region screenshot
hl.bind("SHIFT + Print", hl.dsp.exec_cmd([[mkdir -p ~/Pictures/Screenshots && FILENAME=~/Pictures/Screenshots/screenshot-$(date +'%Y-%m-%d-%H-%M-%S').png && grim -g "$(slurp)" "$FILENAME" && wl-copy < "$FILENAME" && notify-send "Screenshot Saved" "Selection screenshot saved to $FILENAME and copied to clipboard."]]))
hl.bind("SUPER + SHIFT + s", hl.dsp.exec_cmd([[mkdir -p ~/Pictures/Screenshots && FILENAME=~/Pictures/Screenshots/screenshot-$(date +'%Y-%m-%d-%H-%M-%S').png && grim -g "$(slurp)" "$FILENAME" && wl-copy < "$FILENAME" && notify-send "Screenshot Saved" "Selection screenshot saved to $FILENAME and copied to clipboard."]]))
-- This doesn't really work, as you cannot stop the recording
-- hl.bind("SUPER + SHIFT + r", hl.dsp.exec_cmd([[mkdir -p ~/Videos/Screencasts && FILENAME=~/Videos/Screencasts/screencast-$(date +'%Y-%m-%d-%H-%M-%S').mp4 && grim -g "$(slurp)" "$FILENAME" && notify-send "Screencast Saved" "Screencast saved to $FILENAME"]]))

-- +- OpenWhispr dictation ---------------------------------+
-- Ctrl+Super toggles dictation. Hyprland can only bind a modifier-only combo
-- with the second-pressed key as trigger, so both press orders are bound.
-- OpenWhispr's self-managed bind (openwhispr-binds.conf) is deleted by
-- `chezmoi apply` (exact_ dir) and is hyprlang, which this Lua config cannot
-- load, so the binds live here instead.
hl.bind("CTRL + Super_L", hl.dsp.exec_cmd("dbus-send --session --type=method_call --dest=com.openwhispr.App /com/openwhispr/App com.openwhispr.App.Toggle"))
hl.bind("SUPER + Control_L", hl.dsp.exec_cmd("dbus-send --session --type=method_call --dest=com.openwhispr.App /com/openwhispr/App com.openwhispr.App.Toggle"))
