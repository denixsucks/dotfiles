hl.config({
    general = {
        gaps_in     = 3,
        gaps_out    = 6,
        layout      = "dwindle",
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
        kb_options   = "grp:alt_shift_toggle,numpad:mac",
        numlock_by_default = true,
        follow_mouse = 1,
        sensitivity  = 0,
        tablet       = { output = "HDMI-A-1" },
    },
})


for _, screen in ipairs(require("screens")) do
    for i = 1, 10 do
        hl.workspace_rule({ workspace = tostring(screen.tags + i), monitor = screen.name, default = (i == 1) })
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

local function merge(base, extra)
    for key, value in pairs(extra) do
        if type(value) == "table" and type(base[key]) == "table" and value.colors == nil then
            merge(base[key], value)
        else
            base[key] = value
        end
    end
    return base
end

local theme = dofile(os.getenv("HOME") .. "/.config/hypr/theme/hypr.lua")

-- A lone window fills the screen edge to edge, unless the theme keeps gaps.
if not theme.keep_gaps then
    hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
    hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
    hl.window_rule({ name = "solo-tiled", match = { float = false, workspace = "w[tv1]" }, border_size = 0, rounding = 0 })
    hl.window_rule({ name = "solo-full",  match = { float = false, workspace = "f[1]" },   border_size = 0, rounding = 0 })
end

hl.config(merge({
    general = {
        border_size = 2,
        col = { active_border = theme.active, inactive_border = theme.inactive },
    },
    decoration = {
        rounding     = 8,
        dim_inactive = false,
        dim_modal    = false,
        dim_special  = 0,
        shadow       = { enabled = false },
        blur         = { enabled = true, size = 8, passes = 3, noise = 0.015, vibrancy = 0.3, brightness = 1.05 },
    },
    group = {
        col      = { border_active = theme.active, border_inactive = theme.inactive },
        groupbar = { enabled = true, font_family = theme.font },
    },
}, theme.config or {}))

hl.layer_rule({ name = "glass-rofi", match = { namespace = "^rofi$" }, blur = true, ignore_alpha = 0.05 })
