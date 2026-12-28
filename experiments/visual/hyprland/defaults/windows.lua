-- Hyprland example window rules. Expose handles for personal overrides.
MyArch.windows = {}

MyArch.windows.suppress_maximize = hl.window_rule({
    -- Ignore maximize requests from all apps. You'll probably like this.
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})

MyArch.windows.xwayland_drags = hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

-- Hyprland-run windowrule
MyArch.windows.hyprland_run = hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})

MyArch.windows.omaview = hl.window_rule({
    name  = "center-omaview",
    match = { class = "^omaview$" },

    float  = true,
    size   = { "min(monitor_w*0.78,1600)", "min(monitor_h*0.78,1000)" },
    center = true,
})

MyArch.windows.btop = hl.window_rule({
    name = "center-btop",
    match = { class = "^myarch-btop$" },

    float = true,
    size = { "min(monitor_w*0.90,max(720,min(monitor_w*0.78,880)))",
             "min(monitor_h*0.85,max(420,min(monitor_h*0.75,500)))" },
    move = { "(monitor_w-window_w)/2", "(monitor_h-window_h)/2" },
})

MyArch.windows.file_chooser = hl.window_rule({
    name = "center-file-chooser",
    match = { class = "^myarch-file-chooser$" },

    float = true,
    size = { "min(monitor_w*0.88,800)", "min(monitor_h*0.82,560)" },
    move = { "(monitor_w-window_w)/2", "(monitor_h-window_h)/2" },
})
