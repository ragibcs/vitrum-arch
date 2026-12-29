-- Vitrum — Input, Touchpad & Gestures

hl.config({
    input = {
        kb_layout     = "us",
        follow_mouse  = 1,
        sensitivity   = 0,
        accel_profile = "flat",
        repeat_delay  = 260,
        repeat_rate   = 38,

        touchpad = {
            natural_scroll       = true,
            tap_to_click         = true,
            drag_lock            = true,
            disable_while_typing = true,
            scroll_factor        = 0.85,
        },
    },

    gestures = {
        workspace_swipe_distance           = 260,
        workspace_swipe_invert             = true,
        workspace_swipe_min_speed_to_force = 20,
        workspace_swipe_cancel_ratio       = 0.35,
    },
})

hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})
