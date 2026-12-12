-------------
--- INPUT ---
-------------

-- https://wiki.hypr.land/Configuring/Core/Config-Options/#input
hl.config({
    input = {
        kb_layout = "us",
        kb_variant = ",qwerty",
        kb_model = "",
        kb_options = "caps:swapescape,grp:alt_shift_toggle",
        kb_rules = "",

        follow_mouse = 2,

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = false,
        },

    },
})

-- hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
