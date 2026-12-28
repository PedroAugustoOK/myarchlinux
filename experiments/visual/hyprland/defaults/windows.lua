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

    float = true,
    center = true,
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
    center = true,
})

MyArch.windows.file_chooser = hl.window_rule({
    name = "center-file-chooser",
    match = { class = "^myarch-file-chooser$" },

    float = true,
    size = { "min(monitor_w*0.88,800)", "min(monitor_h*0.82,560)" },
    center = true,
})

local system_windows = {
    ["hyprland-run"] = MyArch.windows.hyprland_run,
    ["omaview"] = MyArch.windows.omaview,
    ["myarch-btop"] = MyArch.windows.btop,
    ["myarch-file-chooser"] = MyArch.windows.file_chooser,
}

function MyArch.manages_window_geometry(window)
    if not window or not window.floating or (window.fullscreen or 0) ~= 0 then
        return false
    end
    local rule = system_windows[window.initial_class]
    return (rule and rule:is_enabled()) or window.initial_class == "org.myarch.packages"
end

function MyArch.fit_floating_window(window, recenter)
    local monitor = window and window.monitor
    if not monitor or not window.floating or (window.fullscreen or 0) ~= 0 then
        return
    end
    local width, height = monitor.width, monitor.height
    if monitor.transform % 2 == 1 then
        width, height = height, width
    end
    local reserved = monitor.reserved
    local left = monitor.x + reserved.left + 8
    local top = monitor.y + reserved.top + 8
    local right = monitor.x + math.floor(width / monitor.scale) - reserved.right - 8
    local bottom = monitor.y + math.floor(height / monitor.scale) - reserved.bottom - 8
    local current_width = window.size.width or window.size.x
    local current_height = window.size.height or window.size.y
    local fitted_width = math.min(current_width, right - left)
    local fitted_height = math.min(current_height, bottom - top)
    if fitted_width < 1 or fitted_height < 1 then
        return
    end
    local target = "address:" .. window.address
    local resize = fitted_width < current_width or fitted_height < current_height
    if resize then
        hl.dispatch(hl.dsp.window.resize({ window = target, x = fitted_width, y = fitted_height }))
    end
    local position = window.at
    if recenter or resize or position.x < left or position.y < top
        or position.x + fitted_width > right or position.y + fitted_height > bottom then
        hl.dispatch(hl.dsp.window.center({ window = target }))
    end
end

MyArch.fit_window_on_open = hl.on("window.open", function(window)
    if MyArch.manages_window_geometry(window) then
        MyArch.fit_floating_window(window, false)
    end
end)
