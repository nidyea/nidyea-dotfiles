hl.window_rule({
    name = "suppress-maximize-events",
    match = {
        class = ".*",
    },
    suppress_event = "maximize",
})

hl.window_rule({
    name = "fix-xwayland-drags",
    match = {
        class = "^$",
        title = "^$",
        xwayland = true,
        float = true,
        fullscreen = false,
        pin = false,
    },
    no_focus = true,
})

hl.window_rule({
    name = "move-hyprland-run",
    match = {
        class = "hyprland-run",
    },
    move = "20 monitor_h-120",
})

hl.window_rule({
    name = "sf6",
    match = {
        class = "steam_app_1364780",
    },
    tile = true,
    fullscreen = true,
    workspace = 4,
    suppress_event = "fullscreen maximize activate",
})

hl.window_rule({
    name = "bg3",
    match = {
        class = "bg3",
    },
    fullscreen = true,
    workspace = 4,
})

hl.window_rule({
    name = "steam-games",
    match = {
        class = "^(steam_app_[0-9]+)$",
    },
    float = false,
    workspace = 4,
})
