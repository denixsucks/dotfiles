local floatTitles = {
    "Discord Updater",
    "Sign in to Steam",
    "Steam Guard",
    "Friends List",
    "Picture-in-Picture",
}
for i, title in ipairs(floatTitles) do
    hl.window_rule({ name = "float-title-" .. i, match = { title = ".*" .. title .. ".*" }, float = true, center = true })
end

hl.window_rule({
    name  = "dropdown-term",
    match = { class = "^scratchpad$" },
    workspace = "special:term",
    float = true,
    size  = "monitor_w*0.9 monitor_h*0.4",
    move  = "monitor_w*0.05 36",
})
hl.window_rule({
    name  = "dropdown-music",
    match = { class = "^scratchpad-music$" },
    workspace = "special:music",
    float = true,
    size  = "monitor_w*0.6 monitor_h*0.5",
    move  = "monitor_w*0.2 36",
})

hl.window_rule({ name = "ffxiv-min",     match = { class = "^ffxiv_dx11.exe$" }, min_size = "1032 600" })

hl.window_rule({ name = "suppress-maximize", match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})

hl.window_rule({
    name  = "kde-settings-panels",
    match = { class = "^(kcm_.*|kcmshell6|org.kde.kcmshell6|systemsettings|nm-connection-editor)$" },
    float = true,
    center = true,
    size  = "900 640",
})

hl.window_rule({ name = "noctalia-settings", match = { class = "^dev\\.noctalia\\.Noctalia$" }, float = true, size = "1080 920", center = true })
hl.layer_rule({
    name = "noctalia",
    match = { namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$" },
    no_anim = true,
    ignore_alpha = 0.5,
    blur = true,
    blur_popups = true,
})
hl.window_rule({ name = "nightwatch-launcher", match = { class = "^steam_app_0$", title = "^(Nightwatch Co-op|Setup guide)$" }, float = true, center = true })

-- Unity Editor (XWayland). Menus, dropdowns, context menus and dragged-out tabs
-- open as their own windows titled exactly "Unity"; the editor itself is
-- "<project> - <scene> - ... - Unity <version>". Keep the pop-ups floating
-- exactly where Unity puts them, with no animation, border or shadow, so menus
-- appear at once and stay attached to the cursor.
hl.window_rule({
    name  = "unity-popups",
    match = { class = "^Unity$", title = "^Unity$" },
    float = true,
    no_anim = true,
    no_blur = true,
    no_shadow = true,
    border_size = 0,
    rounding = 0,
})
