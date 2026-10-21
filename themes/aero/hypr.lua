local aqua     = { colors = { "rgba(5fd8ffee)", "rgba(8ff07aee)" }, angle = 45 }
local frost    = "rgba(ffffff66)"

hl.config({
    general = {
        gaps_in     = 5,
        gaps_out    = 10,
        border_size = 2,
        col = {
            active_border   = aqua,
            inactive_border = frost,
        },
    },
    decoration = {
        rounding         = 12,
        dim_inactive     = false,
        active_opacity   = 1.0,
        inactive_opacity = 0.96,
        shadow = {
            enabled      = true,
            range        = 18,
            render_power = 3,
            offset       = "0 4",
            color        = "rgba(0a3c6e66)",
        },
        blur = {
            enabled   = true,
            size      = 8,
            passes    = 3,
            noise     = 0.015,
            vibrancy  = 0.3,
            brightness = 1.05,
            popups    = true,
        },
    },
    group = {
        col = {
            border_active   = aqua,
            border_inactive = frost,
        },
        groupbar = {
            enabled     = true,
            font_family = "Selawik, Inter",
        },
    },
})

for _, ns in ipairs({ "quickshell-bar", "quickshell-popout", "quickshell-frame", "rofi", "notifications" }) do
    hl.layer_rule({ name = "aero-glass-" .. ns, match = { namespace = "^" .. ns .. "$" }, blur = true, ignore_alpha = 0.05 })
end
