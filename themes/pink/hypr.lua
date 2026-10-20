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
        blur         = { enabled = false },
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
