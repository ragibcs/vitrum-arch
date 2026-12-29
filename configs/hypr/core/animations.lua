-- Vitrum — Snappy Liquid Glass Physics Animations
-- Crisp 160-240ms curves: feels fluid like iOS/macOS without wasting GPU frames.

hl.config({
    animations = {
        enabled = true,
    },
})

hl.curve("glassOut",    { type = "bezier", points = { {0.16, 1.0},  {0.30, 1.0} } })
hl.curve("glassSpring", { type = "bezier", points = { {0.22, 1.05}, {0.36, 1.0} } })
hl.curve("glassSnap",   { type = "bezier", points = { {0.05, 0.90}, {0.10, 1.0} } })
hl.curve("linear",      { type = "bezier", points = { {0.0,  0.0},  {1.0,  1.0} } })

hl.animation({ leaf = "windows",          enabled = true,  speed = 2.2, bezier = "glassSpring", style = "popin 96%" })
hl.animation({ leaf = "windowsIn",        enabled = true,  speed = 2.1, bezier = "glassSpring", style = "popin 96%" })
hl.animation({ leaf = "windowsOut",       enabled = true,  speed = 2.4, bezier = "glassOut",    style = "popin 96%" })
hl.animation({ leaf = "windowsMove",      enabled = true,  speed = 2.1, bezier = "glassOut" })

hl.animation({ leaf = "fade",             enabled = true,  speed = 2.5, bezier = "glassOut" })
hl.animation({ leaf = "fadeIn",           enabled = true,  speed = 2.4, bezier = "glassOut" })
hl.animation({ leaf = "fadeOut",          enabled = true,  speed = 2.0, bezier = "glassOut" })
hl.animation({ leaf = "fadeLayersIn",     enabled = true,  speed = 2.2, bezier = "glassOut" })
hl.animation({ leaf = "fadeLayersOut",    enabled = true,  speed = 1.8, bezier = "glassOut" })

hl.animation({ leaf = "layers",           enabled = true,  speed = 2.6, bezier = "glassSnap",   style = "popin 97%" })
hl.animation({ leaf = "border",           enabled = true,  speed = 4.0, bezier = "glassOut" })
hl.animation({ leaf = "borderangle",      enabled = false })
hl.animation({ leaf = "workspaces",       enabled = true,  speed = 2.2, bezier = "glassOut",    style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true,  speed = 2.1, bezier = "glassOut",    style = "slidevert" })
