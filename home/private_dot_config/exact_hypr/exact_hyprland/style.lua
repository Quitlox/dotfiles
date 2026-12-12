---------------------
--- LOOK AND FEEL ---
---------------------

local slate400 = "94a3b8"
local slate200 = "e2e8f0a"

hl.config({
    general = {
        gaps_in = 5,
        gaps_out = { top = 18, right = 18, bottom = 60, left = 18 },

        border_size = 1,

        col = {
            -- active_border = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },

            -- slate 400
            inactive_border = "rgba(94a3b8aa)",
            -- slate 200 e2e8f0 300 cbd5e1
            active_border = "rgba(e2e8f0aa)",
        },

        layout = "hy3",
    },

    decoration = {
        -- Window Rounding
        rounding = 6,

        -- Window Opacity
        active_opacity = 1.0,
        inactive_opacity = 1.0,

        -- Window blur
        blur = {
            enabled = true,
            size = 5,
            passes = 2,
            new_optimizations = true,
            ignore_opacity = true,
            xray = true,
        },

        -- Window Shadow
        shadow = {
            enabled = true,
            range = 30,
            render_power = 3,
            color = "rgba(e2e8f020)",
            color_inactive = "rgba(00000034)",
        },
    },

    animations = {
        enabled = true,
    },
})

hl.curve("myBezier", { type = "bezier", points = { { 0.22, 1 }, { 0.36, 1 } } })

hl.animation({ leaf = "windows", enabled = true, speed = 7, bezier = "myBezier" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 7, bezier = "myBezier", style = "popin 80%" })
hl.animation({ leaf = "border", enabled = true, speed = 10, bezier = "myBezier" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 8, bezier = "myBezier" })
hl.animation({ leaf = "fade", enabled = true, speed = 7, bezier = "myBezier" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 6, bezier = "myBezier" })

hl.window_rule({ match = { title = "obsidian" }, opacity = "0.99" })
hl.window_rule({ match = { title = "Electron" }, opacity = "0.99" })

hl.config({
    misc = {
        force_default_wallpaper = 0, -- Set to 0 or 1 to disable the anime mascot wallpapers
        disable_hyprland_logo = true, -- If true disables the random hyprland logo / anime girl background. :(
    },
})
