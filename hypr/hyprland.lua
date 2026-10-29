local layout = {}
local file = io.open((os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")) .. "/hypr/monitors", "r")
if file then
    for line in file:lines() do
        local name, on, x, y = line:match("^(%S+)%s+(%d)%s+(-?%d+)%s+(-?%d+)$")
        if name then
            layout[name] = { on = on == "1", position = x .. "x" .. y }
        elseif line == "single" then
            layout["DP-1"] = { on = false, position = "0x0" }
        end
    end
    file:close()
end

local function screen(output, mode, position)
    local saved = layout[output]
    hl.monitor({
        output = output,
        mode = mode,
        position = saved and saved.position or position,
        scale = 1,
        disabled = saved ~= nil and not saved.on,
    })
end

screen("DP-1", "1920x1080@143.98", "0x0")
screen("HDMI-A-2", "1920x1080@143.98", "1920x0")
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
