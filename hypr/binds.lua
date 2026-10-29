local mod = "SUPER"
local d   = hl.dsp

local function bind(keys, action, opts)
    hl.bind(keys, action, opts)
end

local function has_window(class)
    for _, w in ipairs(hl.get_windows()) do
        if w.class == class then
            return true
        end
    end
    return false
end

local function dropdown(name, class, cmd)
    return function()
        if not has_window(class) then
            hl.exec_cmd(cmd)
        end
        hl.dispatch(d.workspace.toggle_special(name))
    end
end

local function confirm(question, cmd)
    return d.exec_cmd("[ \"$(printf 'no\\nyes' | rofi -dmenu -p '" .. question .. "')\" = yes ] && " .. cmd)
end

local layouts = { "dwindle", "master", "scrolling" }
local function cycle_layout(step)
    return function()
        local current = hl.get_config("general.layout")
        local index = 1
        for i, name in ipairs(layouts) do
            if name == current then
                index = i
            end
        end
        local nextIndex = (index - 1 + step) % #layouts + 1
        hl.config({ general = { layout = layouts[nextIndex] } })
        hl.notification.create({ text = "layout: " .. layouts[nextIndex], timeout = 1200 })
    end
end

local maximized = {}
local function maximize()
    local w = hl.get_active_window()
    if not w then
        return
    end
    local saved = maximized[w.address]
    if saved then
        maximized[w.address] = nil
        if saved.floating then
            hl.dispatch(d.window.resize({ x = saved.w, y = saved.h }))
            hl.dispatch(d.window.move({ x = saved.x, y = saved.y }))
        else
            hl.dispatch(d.window.float({ action = "disable" }))
        end
        return
    end
    local m = w.monitor
    if not m then
        return
    end
    local gap = hl.get_config("general.gaps_out")
    gap = type(gap) == "table" and (gap.top or 0) or tonumber(gap) or 0
    local r = m.reserved
    maximized[w.address] = { floating = w.floating, x = w.at.x, y = w.at.y, w = w.size.x, h = w.size.y }
    if not w.floating then
        hl.dispatch(d.window.float({ action = "enable" }))
    end
    hl.dispatch(d.window.resize({ x = m.size.width - r.left - r.right - gap * 2, y = m.size.height - r.top - r.bottom - gap * 2 }))
    hl.dispatch(d.window.move({ x = m.position.x + r.left + gap, y = m.position.y + r.top + gap }))
end

bind(mod .. " + Return",          d.exec_cmd("kitty"))
bind(mod .. " + W",               d.exec_cmd("firefox"))
bind(mod .. " + SHIFT + W",       d.exec_cmd("chromium"))
bind(mod .. " + D",               d.exec_cmd("dolphin"))
bind(mod .. " + N",               d.exec_cmd("kitty --class rmpc -e rmpc"))
bind(mod .. " + R",               d.exec_cmd("noctalia msg panel-toggle launcher"))
bind("ALT + space",               d.exec_cmd("noctalia msg panel-toggle launcher"))
bind(mod .. " + V",               d.exec_cmd("noctalia msg panel-toggle launcher /clipboard"))
bind(mod .. " + Escape",          d.exec_cmd("noctalia msg panel-toggle control-center"))
bind(mod .. " + comma",           d.exec_cmd("noctalia msg settings-toggle"))
bind("ALT + Tab",                 d.exec_cmd("noctalia msg window-switcher hold"))
bind(mod .. " + F1",              d.exec_cmd("rofi -dmenu -i -no-custom -p keys -l 20 < ~/.config/hypr/keyhelp.txt"))
bind(mod .. " + A",               dropdown("term",  "scratchpad",       "kitty --class scratchpad"))
bind(mod .. " + S",               dropdown("music", "scratchpad-music", "kitty --class scratchpad-music -e rmpc"))

bind(mod .. " + Q",               d.window.close())
bind(mod .. " + F",               d.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
maximize_global = maximize
bind(mod .. " + M",               maximize)
bind(mod .. " + CTRL + space",    d.window.float({ action = "toggle" }))
bind(mod .. " + SHIFT + P",       d.window.pin({ action = "toggle" }))
bind(mod .. " + C",               d.window.center())
bind(mod .. " + U",               d.focus({ urgent_or_last = true }))
local function screens()
    local list = hl.get_monitors()
    table.sort(list, function(a, b) return a.position.x < b.position.x end)
    return list
end

local function neighbour(step, wrap)
    local list = screens()
    if #list < 2 then
        return nil
    end
    local active = hl.get_active_monitor()
    for i, m in ipairs(list) do
        if m.name == active.name then
            local index = i + step
            if wrap then
                index = (index - 1) % #list + 1
            end
            return list[index] and list[index].name or nil
        end
    end
end

local function send(step, wrap)
    return function()
        local name = neighbour(step, wrap)
        if name then
            hl.dispatch(d.window.move({ monitor = name }))
        end
    end
end

local function swap()
    local list = screens()
    if #list == 2 then
        hl.dispatch(d.workspace.swap_monitors({ monitor1 = list[1].name, monitor2 = list[2].name }))
    end
end

bind(mod .. " + O",               send(1, true))
bind(mod .. " + SHIFT + O",       swap)

local dirs = { left = "left", right = "right", up = "up", down = "down", H = "left", L = "right" }
for key, dir in pairs(dirs) do
    bind(mod .. " + " .. key, d.focus({ direction = dir }))
end
bind(mod .. " + SHIFT + left",  send(-1))
bind(mod .. " + SHIFT + right", send(1))
bind(mod .. " + SHIFT + up",    d.window.swap({ direction = "up" }))
bind(mod .. " + SHIFT + down",  d.window.swap({ direction = "down" }))

local step = 40
bind(mod .. " + CTRL + right", d.window.resize({ x =  step, y = 0, relative = true }), { repeating = true })
bind(mod .. " + CTRL + left",  d.window.resize({ x = -step, y = 0, relative = true }), { repeating = true })
bind(mod .. " + CTRL + up",    d.window.resize({ x = 0, y = -step, relative = true }), { repeating = true })
bind(mod .. " + CTRL + down",  d.window.resize({ x = 0, y =  step, relative = true }), { repeating = true })

bind(mod .. " + space",           cycle_layout(1))
bind(mod .. " + SHIFT + space",   cycle_layout(-1))
bind(mod .. " + CTRL + T",        function() hl.config({ general = { layout = "dwindle" } }) end)
bind(mod .. " + J",               d.layout("togglesplit"))

bind(mod .. " + G",               d.group.toggle())
bind(mod .. " + T",               d.group.next())
bind(mod .. " + SHIFT + T",       d.group.prev())

local offsets = { ["DP-1"] = 0, ["HDMI-A-2"] = 10 }

local function screen_offset()
    local active = hl.get_active_monitor()
    return active and offsets[active.name] or 0
end

local function current_tag()
    local active = hl.get_active_monitor()
    local ws = active and active.active_workspace
    if not ws then
        return 1
    end
    return (ws.id - 1) % 10 + 1
end

local function goto_tag(tag)
    local active = hl.get_active_monitor()
    for _, m in ipairs(hl.get_monitors()) do
        local target = (offsets[m.name] or 0) + tag
        if m.name ~= active.name and (not m.active_workspace or m.active_workspace.id ~= target) then
            hl.dispatch(d.focus({ workspace = target }))
        end
    end
    local target = (offsets[active.name] or 0) + tag
    if not active.active_workspace or active.active_workspace.id ~= target then
        hl.dispatch(d.focus({ workspace = target }))
    else
        hl.dispatch(d.focus({ monitor = active.name }))
    end
end

goto_tag_global = goto_tag

for i = 1, 10 do
    local key = i % 10
    bind(mod .. " + " .. key, function() goto_tag(i) end)
    bind(mod .. " + SHIFT + " .. key, function()
        hl.dispatch(d.window.move({ workspace = screen_offset() + i, follow = false }))
    end)
end
bind(mod .. " + Tab",             d.focus({ workspace = "previous" }))
bind(mod .. " + mouse_down",      function() goto_tag(current_tag() % 10 + 1) end)
bind(mod .. " + mouse_up",        function() goto_tag((current_tag() - 2) % 10 + 1) end)

bind(mod .. " + mouse:272", d.window.drag(),   { mouse = true })
bind(mod .. " + mouse:273", d.window.resize(), { mouse = true })

bind(mod .. " + X",                 d.exec_cmd("hyprlock"))
bind(mod .. " + SHIFT + Q",         confirm("Log out?", "hyprctl dispatch 'hl.dsp.exit()'"))
bind(mod .. " + SHIFT + X",         confirm("Shut down?", "systemctl poweroff"))
bind(mod .. " + SHIFT + BackSpace", confirm("Reboot?", "systemctl reboot"))

bind("Print",         d.exec_cmd("noctalia msg screenshot-region"))
bind("SHIFT + Print", d.exec_cmd("noctalia msg screenshot-fullscreen"))

bind("XF86AudioRaiseVolume", d.exec_cmd("noctalia msg volume-up"), { locked = true, repeating = true })
bind("XF86AudioLowerVolume", d.exec_cmd("noctalia msg volume-down"), { locked = true, repeating = true })
bind("XF86AudioMute",        d.exec_cmd("noctalia msg volume-mute"), { locked = true })
bind("XF86AudioPlay",        d.exec_cmd("playerctl play-pause"),                           { locked = true })
bind("XF86AudioPause",       d.exec_cmd("playerctl play-pause"),                           { locked = true })
bind("XF86AudioNext",        d.exec_cmd("playerctl next"),                                 { locked = true })
bind("XF86AudioPrev",        d.exec_cmd("playerctl previous"),                             { locked = true })
