local pink = "rgba(e93a9aff)"
local grey = "rgba(464646ff)"

hl.config({
    general = {
        border_size = 2,
        col = {
            active_border   = pink,
            inactive_border = grey,
        },
    },
    decoration = {
        rounding     = 8,
        dim_inactive = true,
        dim_strength = 0.15,
        shadow       = { enabled = false },
        blur         = { enabled = true, size = 8, passes = 3, noise = 0.015, vibrancy = 0.3, brightness = 1.05 },
    },
    group = {
        col = {
            border_active   = pink,
            border_inactive = grey,
        },
        groupbar = {
            enabled     = true,
            font_family = "Terminess Nerd Font Propo",
        },
    },
})

hl.layer_rule({ name = "glass-rofi", match = { namespace = "^rofi$" }, blur = true, ignore_alpha = 0.05 })
hl.layer_rule({ name = "glass-quickshell", match = { namespace = "^quickshell-bar$" }, blur = true, ignore_alpha = 0.05 })
hl.layer_rule({ name = "glass-popout", match = { namespace = "^quickshell-(popout|frame)$" }, blur = true, ignore_alpha = 0.05 })
