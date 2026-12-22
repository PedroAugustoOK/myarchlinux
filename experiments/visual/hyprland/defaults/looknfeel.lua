-- Window arrangement, spacing and resizing.
hl.config({
    general = {
        layout = "dwindle",
        gaps_in = 5,
        gaps_out = 10,
        resize_on_border = false,
        allow_tearing = false,
    },
    dwindle = { preserve_split = true },
    master = { new_status = "master" },
    scrolling = { fullscreen_on_one_column = true },
    -- Follow activation requests when an external link opens a tab in an existing window.
    misc = { focus_on_activate = true },
})
