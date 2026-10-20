local pink = "rgba(e93a9aff)"
local grey = "rgba(464646ff)"

hl.config({
    general = {
        gaps_in     = 3,
        gaps_out    = 6,
        border_size = 2,
        col = {
            active_border   = pink,
            inactive_border = grey,
        },
        layout = "dwindle",
    },
    decoration = {
        rounding      = 8,
        dim_inactive  = true,
        dim_strength  = 0.15,
        shadow        = { enabled = false },
        blur          = { enabled = false },
    },
    animations = { enabled = true },
    dwindle    = { preserve_split = true },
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
    cursor = {
        inactive_timeout  = 4,
        hide_on_key_press = true,
        no_warps          = false,
    },
    binds = {
        workspace_back_and_forth = true,
    },
    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
        enable_swallow          = true,
        swallow_regex           = "^(kitty)$",
        focus_on_activate       = false,
    },
    input = {
        kb_layout    = "us,tr",
        kb_options   = "grp:alt_shift_toggle",
        follow_mouse = 1,
        sensitivity  = 0,
    },
})

hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
hl.window_rule({ name = "solo-tiled", match = { float = false, workspace = "w[tv1]" }, border_size = 0, rounding = 0 })
hl.window_rule({ name = "solo-full",  match = { float = false, workspace = "f[1]" },   border_size = 0, rounding = 0 })

local screens = { "DP-1", "HDMI-A-2" }
for index, name in ipairs(screens) do
    local offset = (index - 1) * 10
    for i = 1, 10 do
        hl.workspace_rule({ workspace = tostring(offset + i), monitor = name, default = (i == 1) })
    end
end
