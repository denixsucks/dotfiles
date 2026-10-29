local function single_monitor()
    local file = io.open((os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")) .. "/hypr/monitors", "r")
    if not file then
        return false
    end
    local mode = file:read("*l")
    file:close()
    return mode == "single"
end

hl.monitor({ output = "DP-1",     mode = "1920x1080@143.98", position = "0x0",    scale = 1, disabled = single_monitor() })
hl.monitor({ output = "HDMI-A-2", mode = "1920x1080@143.98", position = "1920x0", scale = 1 })
hl.monitor({ output = "",         mode = "preferred",        position = "auto",   scale = "auto" })

hl.env("XCURSOR_THEME", "breeze_cursors")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "kde")

require("look")
dofile(os.getenv("HOME") .. "/.config/hypr/theme/hypr.lua")
require("binds")
require("rules")
require("autostart")

pcall(require, "local")
