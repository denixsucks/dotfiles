hl.config({
    general = {
        gaps_in     = 3,
        gaps_out    = 6,
        layout = "dwindle",
    },
    animations = { enabled = true },
    dwindle    = { preserve_split = true },
    cursor = {
        inactive_timeout  = 0,
        hide_on_key_press = false,
        no_warps          = true,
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

hl.curve("snap",   { type = "bezier", points = { {0.23, 1}, {0.32, 1} } })
hl.curve("linear", { type = "bezier", points = { {0, 0},    {1, 1}    } })

hl.animation({ leaf = "global",      enabled = true, speed = 3,   bezier = "snap" })
hl.animation({ leaf = "windows",     enabled = true, speed = 2.5, bezier = "snap" })
hl.animation({ leaf = "windowsIn",   enabled = true, speed = 2.5, bezier = "snap",   style = "popin 90%" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 1.5, bezier = "linear", style = "popin 90%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 2.5, bezier = "snap" })
hl.animation({ leaf = "border",      enabled = true, speed = 3,   bezier = "snap" })
hl.animation({ leaf = "fade",        enabled = true, speed = 2,   bezier = "snap" })
hl.animation({ leaf = "layers",      enabled = true, speed = 2,   bezier = "snap",   style = "fade" })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 2,   bezier = "snap",   style = "slidefade 15%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 2.5, bezier = "snap", style = "slidevert" })
