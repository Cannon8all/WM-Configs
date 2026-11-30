-- ============================================================================
-- Zoolander Config — Unified Single-File
-- Performance-focused, scrolling layout, floating-by-default
-- ============================================================================

-- Layout: scrolling only, no tiling
zl.set_layout("scrolling")
zl.set_scrolling({
    width_presets = { 0.25, 0.5, 1 },
})

-- --------------------------------------------------------------------------
-- Input
-- --------------------------------------------------------------------------
zl.set_keyboard({
    repeat_rate = 50,
    repeat_delay = 300,
    numlock = true,
})

zl.set_pointer({
    accel_profile = "flat",
    sensitivity = 0,
    follow_mouse = "click",
})

-- --------------------------------------------------------------------------
-- Presentation (performance-oriented)
-- --------------------------------------------------------------------------
zl.set_presentation({
    allow_tearing = true,
    immediate_fullscreen = true,
    vrr = "fullscreen",
    hdr = "auto",
    direct_scanout = true,
})

-- X11 support
zl.set_xwayland({ force_zero_scaling = true })

-- --------------------------------------------------------------------------
-- Appearance (minimal, performance-focused)
-- --------------------------------------------------------------------------
zl.set_window_style({
    gaps_in = 0,
    gaps_out = 0,
    border_size = 2,
    active_border = "#dbab96",
    inactive_border = "#201e1e",
    rounding = 20,
    rounding_power = 4,
    active_opacity = 0.98,
    inactive_opacity = 0.95,
    fullscreen_opacity = 1.0,
    shadow = { enabled = false },
})

-- No decorations
zl.set_ssd({ enabled = false })

-- No blur (performance)
zl.set_blur({ enabled = false })

-- Subtle dimming
zl.set_dim({ inactive = true, strength = 0.1, special = 0.3, around = 0.02 })

-- Overview
zl.set_overview({ axis = "vertical", rail = "top", scale = 0.8 })

-- --------------------------------------------------------------------------
-- Animations — fast, vertical workspace switching
-- --------------------------------------------------------------------------
zl.set_animations_enabled(true)

-- Workspace switching: vertical slide
zl.set_animation_leaf("workspaces", {
    enabled = true,
    duration = 300,
    easing = "ease_out_cubic",
    style = "slide top",
})

-- Fast window open/close
zl.set_animation_leaf("windows_in", {
    enabled = true,
    duration = 150,
    easing = "ease_out_cubic",
    style = "slide",
})
zl.set_animation_leaf("windows_out", {
    enabled = true,
    duration = 120,
    easing = "ease_out_cubic",
    style = "slide",
})

-- Window move: fast
zl.set_animation_leaf("windows_move", {
    enabled = true,
    duration = 150,
    easing = "ease_out_cubic",
})

-- Fade: fast
zl.set_animation_leaf("fade", {
    enabled = true,
    duration = 100,
    easing = "ease_out_cubic",
})

-- Layers: snappy
zl.set_animation_leaf("layers", {
    enabled = true,
    duration = 200,
    easing = "ease_out_cubic",
    style = "slide",
})

-- Camera and layout: minimal motion
zl.set_animation_leaf("camera", {
    enabled = true,
    duration = 200,
    easing = "ease_out_cubic",
})
zl.set_animation_leaf("layout", {
    enabled = true,
    duration = 180,
    easing = "ease_out_cubic",
})

-- Minimize: quick
zl.set_animation_leaf("windows_minimize", {
    enabled = true,
    duration = 200,
    easing = "ease_out_cubic",
    style = "minimize",
})

-- Layer animation rules
local no_anim = {
    "^(otter-popup)$",
    "^(otter-logout)$",
    "^(otter-polkit)$",
    "^(otter-screenshot)$",
    "^(otter-shot)$",
    "^(otter-rec)$",
    "^(otter-pick)$",
    "^(selection)$",
    "^(otter-launcher)$",
    "^(otter-wallpaper)$",
    "^(otter-overview)$",
    "^(otter-dock)$",
    "^(wayfreeze)$",
}
for _, ns in ipairs(no_anim) do
    zl.add_layer_no_animation_rule(ns)
end
zl.add_layer_blur_rule("^(otter-polkit)$", 0.5)
zl.add_layer_animation_rule("^(otter-notifications)$", "slide right")
zl.add_layer_animation_rule("^(otter-osd)$", "slide bottom")

-- --------------------------------------------------------------------------
-- Split workspaces — 5 per monitor
-- --------------------------------------------------------------------------
local split = require("split_workspaces")
split.setup({
    workspace_count = 5,
    enable_wrapping = false,
})

-- --------------------------------------------------------------------------
-- Floating-by-default: every window floats
-- No global tiling. Window rules below create tiling exceptions.
-- --------------------------------------------------------------------------

-- Tiling exceptions (apps that should tile)
zl.add_window_rule("app_id", "^(steam)$", { content = "game" })
zl.add_window_rule("app_id", "^(steamwebhelper)$", { content = "game" })
zl.add_window_rule("app_id", "^(steam_app_.*)$", { content = "game", force_game_hdr = true })
zl.add_window_rule("app_id", "^(gamescope)$", { content = "game" })
zl.add_window_rule("app_id", "^(faugus)$", { idle_inhibit = true })

-- Float these (launchers, dialogs, utilities)
local float_rules = {
    { id = "^(launcher)$", no_anim = true },
    { id = "^(otter-launcher)$", no_anim = true },
    { id = "^(otter-settings)$" },
    { id = "^(otter-popup)$", no_anim = true },
    { id = "^(otter-logout)$", no_anim = true },
    { id = "^(otter-polkit)$", no_anim = true },
    { id = "^(otter-screenshot)$", no_anim = true },
    { id = "^(otter-shot)$", no_anim = true },
    { id = "^(otter-rec)$", no_anim = true },
    { id = "^(otter-pick)$", no_anim = true },
    { id = "^(otter-overview)$", no_anim = true },
    { id = "^(otter-dock)$", no_anim = true },
    { id = "^(otter-wallpaper)$", no_anim = true },
    { id = "^(otter-pkg)$" },
    { id = "^(io.github.lact-linux)$" },
    { id = "^(nm-connection-editor)$" },
    { id = "^(com.saivert.pwvucontrol)$" },
    { id = "^(org.pulseaudio.pavucontrol)$" },
    { id = "^(io.github.lact-linux)$" },
}
for _, r in ipairs(float_rules) do
    local opts = { float = true }
    if r.no_anim then opts.no_animation = true end
    zl.add_window_rule("app_id", r.id, opts)
end

-- Title-based float rules
zl.add_window_rule("title", "^(Sharing)$", { float = true })
zl.add_window_rule("title", "^(gsr ui)$", { no_animation = true })

-- Idle inhibit for video
zl.add_window_rule("app_id", "^(mpv)$", { content = "video", idle_inhibit = true })

-- --------------------------------------------------------------------------
-- Environment variables
-- --------------------------------------------------------------------------
zl.set_env("MOZ_ENABLE_WAYLAND", "1")
zl.set_env("XDG_SESSION_TYPE", "wayland")
zl.set_env("XDG_CURRENT_DESKTOP", "Zoolander")
zl.set_env("XDG_SESSION_DESKTOP", "Zoolander")
zl.set_env("MOZ_DBUS_REMOTE", "1")
zl.set_env("GDK_BACKEND", "wayland")
zl.set_env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
zl.set_env("QT_WAYLAND_FORCE_DPI", "physical")
zl.set_env("EGL_PLATFORM", "wayland")
zl.set_env("CLUTTER_BACKEND", "wayland")
zl.set_env("TERM", "otter-term")
zl.set_env("TERMINAL", "otter-term")
zl.set_env("FILEMANAGER", "otter-files")
zl.set_env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
zl.set_env("XCURSOR_THEME", "Bibata-Modern-Classic")
zl.set_env("XCURSOR_SIZE", "24")
zl.set_env("STEAM_FORCE_DESKTOPUI_SCALING", "1")

-- --------------------------------------------------------------------------
-- Monitors
-- --------------------------------------------------------------------------
zl.output_rule({
    output = "DP-1",
    width = 2560,
    height = 1440,
    refresh = 165,
})

-- --------------------------------------------------------------------------
-- Startup
-- --------------------------------------------------------------------------
zl.on("startup", function()
    -- D-Bus environment
    zl.exec_command("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    zl.exec_command("dbus-update-activation-environment --systemd DISPLAY WAYLAND_DISPLAY")
    zl.exec_command("systemctl --user import-environment DISPLAY WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")

    -- System setup
    zl.exec_command("xdg-user-dirs-update &")
    zl.exec_command("test -e /live/filesystem.squashfs || otter-pkg &")
    zl.exec_command("dconf write /org/gnome/desktop/interface/cursor-size 24 &")
    zl.exec_command("gsettings set org.cinnamon.desktop.default-applications.terminal exec otter-term &")
    zl.exec_command("test -e /live/filesystem.squashfs && otter-installer &")
    zl.exec_command("test -e /live/filesystem.squashfs || (otter-first-setup --if-pending && otter-welcome --at-login) &")

    -- Otter shell stack
    for _, cmd in ipairs({
        "/usr/libexec/otter-files-session",
        "otter-wallpaper",
        "otter-osd",
        "otter-notifications",
        "otter-polkit",
        "otter-idle",
        "otter-theme-gen",
        "otter-weather --watch 900 --write-cache",
        "otter-search",
        "otter-clip daemon",
        "otter-bar",
    }) do
        zl.exec_command(cmd .. " &")
    end
end)

-- --------------------------------------------------------------------------
-- Key bindings
-- --------------------------------------------------------------------------
local L = zl.MOD_LOGO
local S = zl.MOD_SHIFT
local A = zl.MOD_ALT
local C = zl.MOD_CTRL

-- Mouse
zl.bind_mouse(L, 272, function() return zl.begin_move() end, { description = "Move Window" })
zl.bind_mouse(L, 273, function() return zl.begin_resize() end, { description = "Resize Window" })

-- Core navigation
zl.bind(L, zl.KEY_RETURN, function() return zl.exec_command("otter-term") end, { description = "Terminal" })
zl.bind(L, "d", function() return zl.exec_command("otter-launcher") end, { description = "Launcher" })
zl.bind(L, zl.KEY_SPACE, function() return zl.exec_command("otter-launcher") end, { description = "Launcher" })
zl.bind(L, "q", function() return zl.close_window() end, { description = "Close Window" })
zl.bind(L, "f", function() return zl.toggle_fullscreen() end, { description = "Fullscreen" })
zl.bind(L, "v", function() return zl.toggle_floating() end, { description = "Float Window" })
zl.bind(L, "a", function() return zl.toggle_pin() end, { description = "Pin Window" })
zl.bind(L, zl.KEY_TAB, function() return zl.toggle_overview() end, { description = "Overview" })

-- Focus and move (scrolling layout)
for _, dir in ipairs({ "left", "right", "up", "down" }) do
    local key = zl["KEY_" .. dir:upper()]
    zl.bind(L, key, function() return zl.focus_direction(dir) end, { description = "Focus " .. dir })
    zl.bind(L + S, key, function() return zl.move_window_direction(dir) end, { description = "Move " .. dir })
end

-- Workspace switching (split_workspaces)
for i = 1, split.get_amount_of_workspaces() do
    local name = tostring(i)
    zl.bind(L, name, function() return split.workspace(name) end, { description = "Workspace " .. name })
    zl.bind(L + S, name, function() return split.move_to_workspace_silent(name) end, { description = "Move to Workspace " .. name })
end

-- Cycle workspaces
zl.bind(L + C, zl.KEY_LEFT, split.cycle_workspaces("prev"), { description = "Previous Workspace" })
zl.bind(L + C, zl.KEY_RIGHT, split.cycle_workspaces("next"), { description = "Next Workspace" })

-- Scroll to cycle workspaces
zl.bind_axis(L, zl.AXIS_DOWN, split.cycle_workspaces("next"), { description = "Next Workspace" })
zl.bind_axis(L, zl.AXIS_UP, split.cycle_workspaces("prev"), { description = "Previous Workspace" })

-- Monitor focus
zl.bind(L + C, zl.KEY_UP, function() return zl.focus_monitor("up") end, { description = "Focus Monitor Up" })
zl.bind(L + C, zl.KEY_DOWN, function() return zl.focus_monitor("down") end, { description = "Focus Monitor Down" })

-- Layout actions (scrolling layout)
zl.bind(L + A, zl.KEY_RETURN, function() return zl.layout("primary") end, { description = "Primary Action" })
zl.bind(L + A, zl.KEY_TAB, function() return zl.layout("region", "next") end, { description = "Next Focus Region" })
zl.bind(L + A + S, zl.KEY_TAB, function() return zl.layout("region", "prev") end, { description = "Previous Focus Region" })
zl.bind(L + C, zl.KEY_RETURN, function() return zl.layout("inspect") end, { description = "Inspect Window" })
zl.bind(L + C, zl.KEY_SPACE, function() return zl.layout("commands") end, { description = "Layout Commands" })
zl.bind(L + C, string.byte("="), function() return zl.layout("zoom", 1) end, { description = "Zoom In" })
zl.bind(L + C, string.byte("-"), function() return zl.layout("zoom", -1) end, { description = "Zoom Out" })
zl.bind(L + C, string.byte("0"), function() return zl.layout("zoom", 0) end, { description = "Reset Zoom" })
zl.bind(L + A, zl.KEY_LEFT, function() return zl.move_column("left") end, { description = "Move Column Left" })
zl.bind(L + A, zl.KEY_RIGHT, function() return zl.move_column("right") end, { description = "Move Column Right" })
zl.bind(L + A + S, zl.KEY_LEFT, function() return zl.cycle_column_width("prev") end, { description = "Cycle Width Prev" })
zl.bind(L + A + S, zl.KEY_RIGHT, function() return zl.cycle_column_width("next") end, { description = "Cycle Width Next" })

-- Media keys
zl.bind(0, 0x1008ff13, function() return zl.exec_command("otter-osd volume-up 5") end, { description = "Volume Up", repeating = true })
zl.bind(0, 0x1008ff11, function() return zl.exec_command("otter-osd volume-down 5") end, { description = "Volume Down", repeating = true })
zl.bind(0, 0x1008ff12, function() return zl.exec_command("otter-osd volume-mute-toggle") end, { description = "Mute" })
zl.bind(0, 0x1008ff02, function() return zl.exec_command("otter-osd brightness-up 5") end, { description = "Brightness Up", repeating = true })
zl.bind(0, 0x1008ff03, function() return zl.exec_command("otter-osd brightness-down 5") end, { description = "Brightness Down", repeating = true })
zl.bind(0, 0xffe5, function() return zl.exec_command("otter-osd caps-lock") end, { description = "Caps Lock OSD" })
zl.bind(0, 0x1008ff14, function() return zl.exec_command("playerctl play-pause") end, { description = "Play/Pause" })
zl.bind(0, 0x1008ff15, function() return zl.exec_command("playerctl stop") end, { description = "Stop" })
zl.bind(0, 0x1008ff16, function() return zl.exec_command("playerctl previous") end, { description = "Previous Track" })
zl.bind(0, 0x1008ff17, function() return zl.exec_command("playerctl next") end, { description = "Next Track" })

-- Screenshot (0xff61 = PrintScreen)
local PR = 0xff61
zl.bind(0, PR, function() return zl.exec_command("otter-screenshot --freeze") end, { description = "Screenshot (freeze)" })
zl.bind(C, PR, function() return zl.exec_command("otter-screenshot --output ~/Pictures/screenshot.png") end, { description = "Save Screenshot" })
zl.bind(S, PR, function() return zl.exec_command("otter-screenshot --fullscreen") end, { description = "Fullscreen Screenshot" })
zl.bind(S + C, PR, function() return zl.exec_command("otter-screenshot --freeze --fullscreen") end, { description = "Fullscreen Screenshot (freeze)" })

-- HDR toggle
zl.bind(L + C, "h", function() return zl.toggle_hdr() end, { description = "Toggle HDR" })

-- Log out
zl.bind(L + S, "q", function() return zl.exec_command("otter-logout") end, { description = "Log Out" })

-- Reload config
zl.bind(L + C, zl.KEY_ESCAPE, function()
    return zl.exec_command("zoolanderctl reload && otter-osd message 'Config reloaded'")
end, { description = "Reload Config" })
