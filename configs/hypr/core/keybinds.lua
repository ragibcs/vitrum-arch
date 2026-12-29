-- ===========================================================================
-- Vitrum OS — HyDE-Familiar + Next-Gen Advanced Keybindings (Hyprland 0.57+ Lua)
-- Zero conflicts! Every `desc = "[Category] ..."` bind is live-parsed and
-- executable from the Interactive Keybinds Menu (`Super + /` or `Super + Ctrl + K`)!
-- ===========================================================================

local home = os.getenv("HOME") or ""
local scripts = home .. "/.local/share/vitrum/repo/scripts"
local term = "footclient --no-wait"
local termFallback = "foot"
local files = "thunar"
local browser = scripts .. "/helpers/launch-browser.sh"
local mainMod = "SUPER"

-- ---------------------------------------------------------------------------
-- Applications (HyDE Muscle-Memory Compatible)
-- ---------------------------------------------------------------------------
hl.bind(mainMod .. " + Return",       hl.dsp.exec_cmd(term .. " || " .. termFallback),            { desc = "[Apps] Open Terminal (Foot <15ms)" })
hl.bind(mainMod .. " + T",            hl.dsp.exec_cmd(term .. " || " .. termFallback),            { desc = "[Apps] Open Terminal (HyDE alias)" })
hl.bind(mainMod .. " + SHIFT + Return", hl.dsp.exec_cmd(term .. " --app-id=vitrum-float || " .. termFallback .. " --app-id=vitrum-float"), { desc = "[Apps] Open Floating Glass Terminal" })
hl.bind(mainMod .. " + Grave",        hl.dsp.exec_cmd(scripts .. "/helpers/quake-term.sh"),       { desc = "[Apps] Drop-Down Quake Glass Terminal" })
hl.bind(mainMod .. " + A",            hl.dsp.exec_cmd("rofi -show drun -theme ~/.config/rofi/launcher.rasi"),                         { desc = "[Apps] App Launcher (HyDE Super+A)" })
hl.bind(mainMod .. " + Space",        hl.dsp.exec_cmd("rofi -show drun -theme ~/.config/rofi/launcher.rasi"),                         { desc = "[Apps] App Launcher (Super+Space)" })
hl.bind(mainMod .. " + K",            hl.dsp.exec_cmd(scripts .. "/helpers/quick-actions.sh"),    { desc = "[Apps] Spotlight Command Palette & Calculator" })
hl.bind(mainMod .. " + SHIFT + Space", hl.dsp.exec_cmd("rofi -show window -theme ~/.config/rofi/launcher.rasi"),                      { desc = "[Apps] Window Switcher Overview" })
hl.bind(mainMod .. " + E",            hl.dsp.exec_cmd(files),                                     { desc = "[Apps] File Manager (Thunar)" })
hl.bind(mainMod .. " + SHIFT + E",    hl.dsp.exec_cmd(term .. " -e yazi || " .. termFallback .. " -e yazi"), { desc = "[Apps] Blazing TUI File Manager (Yazi)" })
hl.bind(mainMod .. " + B",            hl.dsp.exec_cmd(browser),                                   { desc = "[Apps] Default Web Browser" })
hl.bind(mainMod .. " + C",            hl.dsp.exec_cmd(scripts .. "/helpers/launch-editor.sh"),    { desc = "[Apps] Code Editor (Smart Detect)" })
hl.bind(mainMod .. " + V",            hl.dsp.exec_cmd(scripts .. "/helpers/clipboard.sh"),        { desc = "[Apps] Clipboard History (HyDE Super+V)" })
hl.bind(mainMod .. " + SHIFT + V",    hl.dsp.exec_cmd(scripts .. "/vitrum clip-clear"),           { desc = "[Apps] Wipe Clipboard History" })
hl.bind(mainMod .. " + Escape",       hl.dsp.exec_cmd(term .. " --app-id=vitrum-float -e btop || " .. termFallback .. " --app-id=vitrum-float -e btop"), { desc = "[Apps] System Resource Monitor (btop)" })

-- ---------------------------------------------------------------------------
-- Glass UI/UX, Themes, Bar, Control Center & Power Modes (0 MB Idle RAM)
-- ---------------------------------------------------------------------------
hl.bind(mainMod .. " + D",            hl.dsp.exec_cmd(scripts .. "/helpers/control-center.sh"),   { desc = "[Glass UI] Liquid Glass Control Center" })
hl.bind(mainMod .. " + SHIFT + T",    hl.dsp.exec_cmd(scripts .. "/vitrum theme menu"),           { desc = "[Glass UI] Visual Theme Gallery (15 Themes)" })
hl.bind(mainMod .. " + SHIFT + W",    hl.dsp.exec_cmd(scripts .. "/helpers/wallpaper.sh menu"),   { desc = "[Glass UI] Wallpaper Gallery (30+ Artworks)" })
hl.bind(mainMod .. " + ALT + right",  hl.dsp.exec_cmd(scripts .. "/helpers/wallpaper.sh next"),   { desc = "[Glass UI] Next Wallpaper" })
hl.bind(mainMod .. " + ALT + left",   hl.dsp.exec_cmd(scripts .. "/helpers/wallpaper.sh prev"),   { desc = "[Glass UI] Previous Wallpaper" })
hl.bind(mainMod .. " + CTRL + W",     hl.dsp.exec_cmd(scripts .. "/helpers/wallpaper.sh dynamic"), { desc = "[Glass UI] Dynamic Matugen Glass from Wallpaper" })
hl.bind(mainMod .. " + ALT + up",     hl.dsp.exec_cmd(scripts .. "/helpers/bar-style.sh toggle"), { desc = "[Glass UI] Cycle Status Bar Layout (Floating/Slim/Bottom)" })
hl.bind(mainMod .. " + ALT + down",   hl.dsp.exec_cmd(scripts .. "/helpers/bar-style.sh toggle"))
hl.bind(mainMod .. " + SHIFT + B",    hl.dsp.exec_cmd("pkill -SIGUSR1 waybar"),                   { desc = "[Glass UI] Toggle Waybar Visibility" })
hl.bind(mainMod .. " + SHIFT + P",    hl.dsp.exec_cmd(scripts .. "/helpers/perf-mode.sh toggle"), { desc = "[Glass UI] Cycle Perf Tier (Ultra/Glass/Balanced/Eco)" })
hl.bind(mainMod .. " + Z",            hl.dsp.exec_cmd(scripts .. "/helpers/zen-mode.sh toggle"),  { desc = "[Glass UI] Toggle Zen Focus Mode" })
hl.bind(mainMod .. " + ALT + N",      hl.dsp.exec_cmd(scripts .. "/helpers/nightlight.sh toggle"), { desc = "[Glass UI] Toggle Night Light (4200K Eye-Care)" })
hl.bind(mainMod .. " + ALT + C",      hl.dsp.exec_cmd(scripts .. "/helpers/caffeine.sh toggle"),  { desc = "[Glass UI] Toggle Caffeine (Keep Awake)" })
hl.bind(mainMod .. " + ALT + A",      hl.dsp.exec_cmd(scripts .. "/helpers/audio-menu.sh"),       { desc = "[Glass UI] Switch Audio Output Device (PipeWire)" })
hl.bind(mainMod .. " + Period",       hl.dsp.exec_cmd(scripts .. "/helpers/emoji.sh"),            { desc = "[Glass UI] Emoji & Symbol Picker" })
hl.bind(mainMod .. " + Slash",        hl.dsp.exec_cmd(scripts .. "/helpers/keybinds.sh"),         { desc = "[Glass UI] Interactive Keybinds Cheatsheet" })
hl.bind(mainMod .. " + CTRL + K",     hl.dsp.exec_cmd(scripts .. "/helpers/keybinds.sh"),         { desc = "[Glass UI] Keybinds Cheatsheet (HyDE alias)" })
hl.bind(mainMod .. " + N",            hl.dsp.exec_cmd("makoctl dismiss -a"),                      { desc = "[Glass UI] Dismiss All Notifications" })
hl.bind(mainMod .. " + SHIFT + N",    hl.dsp.exec_cmd(scripts .. "/helpers/osd.sh dnd-toggle"),   { desc = "[Glass UI] Toggle Do Not Disturb" })
hl.bind(mainMod .. " + L",            hl.dsp.exec_cmd("hyprlock"),                                { desc = "[System] Lock Screen (Liquid Glass)" })
hl.bind(mainMod .. " + BackSpace",    hl.dsp.exec_cmd(scripts .. "/helpers/powermenu.sh"),        { desc = "[System] Power Menu (HyDE Super+BackSpace)" })
hl.bind(mainMod .. " + X",            hl.dsp.exec_cmd(scripts .. "/helpers/powermenu.sh"),        { desc = "[System] Power Menu (Alias)" })
hl.bind(mainMod .. " + SHIFT + R",    hl.dsp.exec_cmd(scripts .. "/vitrum reload"),               { desc = "[System] Hot-Reload Hyprland, Waybar & Mako" })
hl.bind(mainMod .. " + SHIFT + U",    hl.dsp.exec_cmd(term .. " --app-id=vitrum-float -e sh -c 'vitrum update; read -n 1 -p \"Press any key to close...\"'"), { desc = "[System] Update Vitrum OS" })

-- ---------------------------------------------------------------------------
-- Capture Suite (Screenshots, Color Picker & Screen Recorder)
-- ---------------------------------------------------------------------------
hl.bind("Print",                       hl.dsp.exec_cmd(scripts .. "/helpers/screenshot.sh region"), { desc = "[Capture] Region Screenshot + Annotate (Satty)" })
hl.bind(mainMod .. " + SHIFT + Print", hl.dsp.exec_cmd(scripts .. "/helpers/screenshot.sh region"))
hl.bind(mainMod .. " + Print",         hl.dsp.exec_cmd(scripts .. "/helpers/screenshot.sh full"),   { desc = "[Capture] Fullscreen Screenshot" })
hl.bind("ALT + Print",                 hl.dsp.exec_cmd(scripts .. "/helpers/screenshot.sh window"), { desc = "[Capture] Active Window Screenshot" })
hl.bind(mainMod .. " + SHIFT + C",     hl.dsp.exec_cmd(scripts .. "/helpers/colorpicker.sh"),       { desc = "[Capture] Screen Color Picker (Hex)" })
hl.bind(mainMod .. " + ALT + R",       hl.dsp.exec_cmd(scripts .. "/helpers/recorder.sh toggle"),   { desc = "[Capture] Screen Recorder Toggle (MP4)" })

-- ---------------------------------------------------------------------------
-- Advanced Window, Group (Tabs) & Layout Management
-- ---------------------------------------------------------------------------
hl.bind(mainMod .. " + Q",         hl.dsp.window.close(),                                         { desc = "[Window] Close Active Window" })
hl.bind("ALT + F4",                hl.dsp.window.close())
hl.bind(mainMod .. " + W",         hl.dsp.window.float({ action = "toggle" }),                    { desc = "[Window] Toggle Floating (HyDE Super+W)" })
hl.bind(mainMod .. " + ALT + W",   hl.dsp.window.center(),                                        { desc = "[Window] Center Floating Window" })
hl.bind(mainMod .. " + F",         hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }), { desc = "[Window] True Fullscreen" })
hl.bind("ALT + Return",            hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mainMod .. " + M",         hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }),  { desc = "[Window] Maximize / Monocle (Keep Bar)" })
hl.bind(mainMod .. " + J",         hl.dsp.layout("togglesplit"),                                  { desc = "[Window] Toggle Split Direction (HyDE Super+J)" })
hl.bind(mainMod .. " + P",         hl.dsp.window.pseudo(),                                        { desc = "[Window] Toggle Pseudo-Tile" })
hl.bind(mainMod .. " + O",         hl.dsp.window.pin(),                                           { desc = "[Window] Pin Floating Window Across Workspaces" })
hl.bind(mainMod .. " + SHIFT + O", hl.dsp.window.set_prop({ prop = "opaque", value = "toggle" }), { desc = "[Window] Toggle Active Window Opaque/Glass" })
hl.bind(mainMod .. " + ALT + L",   hl.dsp.exec_cmd(scripts .. "/helpers/layout-toggle.sh"),       { desc = "[Window] Switch Layout (Dwindle <-> Master)" })

-- Tabbed Window Groups (Liquid Glass Groupbar)
hl.bind(mainMod .. " + G",           hl.dsp.group.toggle(),                                       { desc = "[Window] Toggle Tabbed Window Group" })
hl.bind(mainMod .. " + Tab",         hl.dsp.group.next(),                                         { desc = "[Window] Next Tab in Window Group" })
hl.bind(mainMod .. " + SHIFT + Tab", hl.dsp.group.prev(),                                         { desc = "[Window] Previous Tab in Window Group" })
hl.bind("ALT + Tab",                 hl.dsp.window.cycle_next(),                                  { desc = "[Window] Cycle Next Window" })
hl.bind("ALT + SHIFT + Tab",         hl.dsp.window.cycle_next({ prev = true }),                   { desc = "[Window] Cycle Previous Window" })

-- Focus Navigation (Arrows)
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }),                              { desc = "[Window] Focus Left / Right / Up / Down" })
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Swap / Move Windows (Arrows + Vim)
hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.move({ direction = "left" }),                { desc = "[Window] Move/Swap Window (Shift+Arrows/HJKL)" })
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.move({ direction = "down" }))
hl.bind(mainMod .. " + SHIFT + H",     hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + L",     hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + K",     hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + J",     hl.dsp.window.move({ direction = "down" }))

-- Quick Resize (Repeatable — Super+R enters dedicated Precision Resize Mode!)
hl.bind(mainMod .. " + SHIFT + CTRL + left",  hl.dsp.window.resize({ x = -35, y = 0, relative = true }), { repeating = true, desc = "[Window] Quick Resize Window (Shift+Ctrl+Arrows)" })
hl.bind(mainMod .. " + SHIFT + CTRL + right", hl.dsp.window.resize({ x = 35,  y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + CTRL + up",    hl.dsp.window.resize({ x = 0,   y = -35, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + CTRL + down",  hl.dsp.window.resize({ x = 0,   y = 35, relative = true }),  { repeating = true })

-- Precision Resize Submap (Super+R -> Arrows/HJKL -> Esc/Enter)
hl.bind(mainMod .. " + R", hl.dsp.submap("resize"), { desc = "[Window] Enter Precision Resize Mode (Esc to exit)" })
hl.define_submap("resize", function()
    hl.bind("right",  hl.dsp.window.resize({ x = 25,  y = 0, relative = true }),  { repeating = true })
    hl.bind("left",   hl.dsp.window.resize({ x = -25, y = 0, relative = true }),  { repeating = true })
    hl.bind("up",     hl.dsp.window.resize({ x = 0,   y = -25, relative = true }), { repeating = true })
    hl.bind("down",   hl.dsp.window.resize({ x = 0,   y = 25, relative = true }),  { repeating = true })
    hl.bind("L",      hl.dsp.window.resize({ x = 25,  y = 0, relative = true }),  { repeating = true })
    hl.bind("H",      hl.dsp.window.resize({ x = -25, y = 0, relative = true }),  { repeating = true })
    hl.bind("K",      hl.dsp.window.resize({ x = 0,   y = -25, relative = true }), { repeating = true })
    hl.bind("J",      hl.dsp.window.resize({ x = 0,   y = 25, relative = true }),  { repeating = true })
    hl.bind("escape", hl.dsp.submap("reset"))
    hl.bind("Return", hl.dsp.submap("reset"))
end)

-- ---------------------------------------------------------------------------
-- Workspaces, Silent Moves & Scratchpads
-- ---------------------------------------------------------------------------
-- bind-doc: Super + 1..0 | [Workspaces] Switch Workspace 1..10
-- bind-doc: Super + Shift + 1..0 | [Workspaces] Move Window to Workspace 1..10
-- bind-doc: Super + Alt + 1..0 | [Workspaces] Silently Send Window to Workspace 1..10
for i = 1, 10 do
    local key = tostring(i % 10)
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
    hl.bind(mainMod .. " + ALT + " .. key,   hl.dsp.window.move({ workspace = i, silent = true }))
end

hl.bind(mainMod .. " + CTRL + right", hl.dsp.focus({ workspace = "r+1" }),                        { desc = "[Workspaces] Next / Previous Workspace" })
hl.bind(mainMod .. " + CTRL + left",  hl.dsp.focus({ workspace = "r-1" }))
hl.bind(mainMod .. " + CTRL + down",  hl.dsp.focus({ workspace = "empty" }),                      { desc = "[Workspaces] Jump to First Empty Workspace" })
hl.bind(mainMod .. " + S",            hl.dsp.workspace.toggle_special("scratchpad"),              { desc = "[Workspaces] Toggle Scratchpad (HyDE Super+S)" })
hl.bind(mainMod .. " + SHIFT + S",    hl.dsp.window.move({ workspace = "special:scratchpad" }),   { desc = "[Workspaces] Send Window to Scratchpad" })

hl.bind(mainMod .. " + mouse_down",   hl.dsp.focus({ workspace = "e+1" }),                        { desc = "[Workspaces] Scroll Through Workspaces" })
hl.bind(mainMod .. " + mouse_up",     hl.dsp.focus({ workspace = "e-1" }))

-- Mouse Drag Move / Resize
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- ---------------------------------------------------------------------------
-- Hardware Media, Volume & Brightness Keys (Mako Progress OSD)
-- ---------------------------------------------------------------------------
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd(scripts .. "/helpers/osd.sh vol-up"),      { locked = true, repeating = true, desc = "[Media] Volume Up / Down / Mute" })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd(scripts .. "/helpers/osd.sh vol-down"),    { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd(scripts .. "/helpers/osd.sh vol-mute"),    { locked = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd(scripts .. "/helpers/osd.sh mic-mute"),    { locked = true, desc = "[Media] Mute Microphone" })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd(scripts .. "/helpers/osd.sh bright-up"),   { locked = true, repeating = true, desc = "[Media] Brightness Up / Down" })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(scripts .. "/helpers/osd.sh bright-down"), { locked = true, repeating = true })
hl.bind("XF86AudioPlay",         hl.dsp.exec_cmd("playerctl play-pause"),                   { locked = true, desc = "[Media] Play / Pause / Next / Prev" })
hl.bind("XF86AudioNext",         hl.dsp.exec_cmd("playerctl next"),                         { locked = true })
hl.bind("XF86AudioPrev",         hl.dsp.exec_cmd("playerctl previous"),                     { locked = true })
