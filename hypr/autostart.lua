local function shell()
    local file = io.open((os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")) .. "/hypr/shell", "r")
    if not file then
        return "quickshell"
    end
    local name = file:read("*l")
    file:close()
    return name == "noctalia" and "noctalia" or "quickshell"
end

hl.on("hyprland.start", function ()
    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("hypridle")
    if shell() == "noctalia" then
        hl.exec_cmd("noctalia")
        hl.exec_cmd("env QS_FRAME_ONLY=1 quickshell")
    else
        hl.exec_cmd("awww-daemon")
        hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/wallpaper --restore")
        hl.exec_cmd("mako")
        hl.exec_cmd("quickshell")
    end
    hl.exec_cmd("easyeffects --hide-window --service-mode")
end)
