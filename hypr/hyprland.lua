local screens = require("screens")

local layout = {}
local file = io.open((os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")) .. "/hypr/monitors", "r")
if file then
    for line in file:lines() do
        local name, on, x, y = line:match("^(%S+)%s+(%d)%s+(-?%d+)%s+(-?%d+)$")
        if name then
            layout[name] = { on = on == "1", position = x .. "x" .. y }
        end
    end
    file:close()
end

for _, screen in ipairs(screens) do
    local saved = layout[screen.name]
    hl.monitor({
        output   = screen.name,
        mode     = screen.mode,
        position = saved and saved.position or screen.position,
        scale    = 1,
        disabled = saved ~= nil and not saved.on,
    })
end
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

hl.env("XCURSOR_THEME", "breeze_cursors")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")

require("look")
require("binds")
require("rules")
require("autostart")

pcall(require, "local")
