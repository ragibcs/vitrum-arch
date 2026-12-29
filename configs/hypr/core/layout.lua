-- Vitrum — Layout & Low-CPU/Low-GPU Compositor Tuning

hl.config({
    general = {
        gaps_in                 = 6,
        gaps_out                = 12,
        layout                  = "dwindle",
        resize_on_border        = true,
        extend_border_grab_area = 14,
        allow_tearing           = false,
    },

    dwindle = {
        preserve_split = true,
        smart_split    = false,
        smart_resizing = true,
    },

    master = {
        new_status = "master",
        mfact      = 0.55,
    },

    -- Performance-first compositor settings (huge GPU/CPU + battery savings!)
    misc = {
        vrr                          = 1,
        disable_hyprland_logo        = true,
        disable_splash_rendering     = true,
        force_default_wallpaper      = 0,
        animate_manual_resizes       = false,
        animate_mouse_windowdragging = false,
        enable_swallow               = false,
        focus_on_activate            = true,
        mouse_move_enables_dpms      = true,
        key_press_enables_dpms       = true,
        middle_click_paste           = false,
    },

    debug = {
        vfr = true,
    },

    -- Direct scanout bypasses compositor for fullscreen games & video (near-0% GPU overhead)
    render = {
        direct_scanout = 2,
    },

    xwayland = {
        force_zero_scaling = true,
    },

    ecosystem = {
        no_update_news  = true,
        no_donation_nag = true,
    },
})
