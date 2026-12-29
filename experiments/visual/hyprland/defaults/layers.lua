-- Hyprland example configuration: layers.

-- Misc
hl.config({
    misc = {
        -- Keep wake input available even while the bar is restarting.
        mouse_move_enables_dpms = true,
        key_press_enables_dpms = true,
        force_default_wallpaper = -1,    -- Set to 0 or 1 to disable the anime mascot wallpapers
        disable_hyprland_logo   = false, -- If true disables the random hyprland logo / anime girl background. :(
    },
})

-- Keep the tray menus quick and perceptible; personal layers.lua can disable this rule.
MyArch.layers = {}
MyArch.layers.tray_menu_motion = hl.layer_rule({
    name = "myarch-tray-menu-motion",
    match = { namespace = "^myarch-tray(-app-menu)?$" },
    animation = "popin 94%",
})

MyArch.layers.level_osd_motion = hl.layer_rule({
    name = "myarch-level-osd-motion",
    match = { namespace = "^myarch-level-osd$" },
    no_anim = true,
})

-- Layers
hl.config({
    layers = {
        allow_new_top_layers_over_existing_fullscreen = true, -- Set to false to make newly mapped top layers render below existing covering fullscreen window
    },
})
