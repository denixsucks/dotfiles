local active   = { colors = { "rgba(61afefff)", "rgba(c678ddff)" }, angle = 45 }
local inactive = "rgba(3e4451ff)"

hl.config({
    general = {
        border_size = 2,
        col = {
            active_border   = active,
            inactive_border = inactive,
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
            border_active   = active,
            border_inactive = inactive,
        },
        groupbar = {
            enabled     = true,
            font_family = "JetBrainsMono Nerd Font Propo",
        },
    },
})

hl.layer_rule({ name = "glass-rofi", match = { namespace = "^rofi$" }, blur = true, ignore_alpha = 0.05 })
hl.layer_rule({ name = "glass-quickshell", match = { namespace = "^quickshell-bar$" }, blur = true, ignore_alpha = 0.05 })
hl.layer_rule({ name = "glass-popout", match = { namespace = "^quickshell-(popout|frame)$" }, blur = true, ignore_alpha = 0.05 })
