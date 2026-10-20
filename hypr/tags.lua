local offsets = { ["DP-1"] = 0, ["HDMI-A-2"] = 10 }
local state = (os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/hypr-tags"

local function write()
    local used = {}
    for _, w in ipairs(hl.get_windows()) do
        if w.workspace and w.workspace.id > 0 then
            used[w.workspace.id] = true
        end
    end
    local lines = {}
    for _, m in ipairs(hl.get_monitors()) do
        local offset = offsets[m.name] or 0
        local active = m.active_workspace and (m.active_workspace.id - 1) % 10 + 1 or 0
        local occupied = {}
        for i = 1, 10 do
            if used[offset + i] then
                occupied[#occupied + 1] = tostring(i)
            end
        end
        lines[#lines + 1] = m.name .. " " .. active .. " ," .. table.concat(occupied, ",") .. ","
    end
    local f = io.open(state, "w")
    if f then
        f:write(table.concat(lines, "\n"), "\n")
        f:close()
    end
    hl.exec_cmd("pkill -RTMIN+8 -x waybar")
end

for _, event in ipairs({ "hyprland.start", "workspace.active", "workspace.created", "workspace.removed",
    "window.open", "window.close", "window.move_to_workspace", "monitor.focused" }) do
    hl.on(event, write)
end

write()
