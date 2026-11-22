-- minimal: thin borders, roomy gaps, soft shadows, light blur.
return {
    active    = "rgba(e93a9acc)",
    inactive  = "rgba(ffffff14)",
    font      = "Intel One Mono",
    keep_gaps = true,
    config = {
        general = {
            gaps_in     = 4,
            gaps_out    = 9,
            border_size = 1,
        },
        decoration = {
            rounding       = 12,
            active_opacity   = 1.0,
            inactive_opacity = 0.96,
            shadow = { enabled = true, range = 24, render_power = 3, offset = "0 6", color = "rgba(00000055)", color_inactive = "rgba(00000030)" },
            blur   = { enabled = true, size = 6, passes = 2, noise = 0.01, vibrancy = 0.15, brightness = 1.0 },
        },
    },
}
