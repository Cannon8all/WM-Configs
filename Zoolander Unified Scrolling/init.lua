-- Zoolander Config — Unified Single-File
-- Performance-focused, scrolling layout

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
-- Layout
-- --------------------------------------------------------------------------
zl.set_layout("scrolling", 0.5)
zl.set_scrolling({
    width_presets = { 0.25, 0.50, 0.75, 1 },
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
    follow_mouse = "focus",
})

-- --------------------------------------------------------------------------
-- Presentation
-- --------------------------------------------------------------------------
zl.set_presentation({
    allow_tearing = true,
    immediate_fullscreen = true,
    vrr = "fullscreen",
    hdr = "auto",
    direct_scanout = true,
})
zl.set_xwayland({ force_zero_scaling = true })

-- --------------------------------------------------------------------------
-- Appearance
-- --------------------------------------------------------------------------
zl.set_window_style({
    gaps_in = 0,
    gaps_out = 0,
    border_size = 2,
    active_border = "#dbab96",
    inactive_border = "#201e1e",
    rounding = 20,
    rounding_power = 4,
    active_opacity = 1.0,
    inactive_opacity = 1.0,
    fullscreen_opacity = 1.0,
    shadow = { enabled = false },
})

zl.set_ssd({
    enabled = true,
    floating_workspaces_only = true,
    include_floating_windows = true,
    follow_theme = true,
    border = 2,
})
zl.set_blur({ enabled = false })
zl.set_dim({ inactive = false, strength = 0, special = 0, around = 0 })
zl.set_overview({ axis = "vertical", rail = "top", scale = 0.75 })

-- --------------------------------------------------------------------------
-- Animations
-- --------------------------------------------------------------------------
zl.set_animations_enabled(true)
zl.set_animation_leaf("workspaces", { enabled = true, duration = 300, easing = "ease_out_cubic", style = "slide top" })
zl.set_animation_leaf("windows_in", { enabled = true, duration = 150, easing = "ease_out_cubic", style = "slide" })
zl.set_animation_leaf("windows_out", { enabled = true, duration = 120, easing = "ease_out_cubic", style = "slide" })
zl.set_animation_leaf("windows_move", { enabled = true, duration = 120, easing = "linear" })
zl.set_animation_leaf("fade", { enabled = true, duration = 100, easing = "ease_out_cubic" })
zl.set_animation_leaf("layers", { enabled = true, duration = 200, easing = "ease_out_cubic", style = "slide" })
zl.set_animation_leaf("camera", { enabled = true, duration = 200, easing = "ease_out_cubic" })
zl.set_animation_leaf("layout", { enabled = true, duration = 50, easing = "ease_out_cubic" })
zl.set_animation_leaf("windows_minimize", { enabled = true, duration = 200, easing = "ease_out_cubic", style = "minimize" })

-- --------------------------------------------------------------------------
-- Layer rules
-- --------------------------------------------------------------------------
local no_anim = {
    "^(otter-popup)$", "^(otter-logout)$", "^(otter-polkit)$",
    "^(otter-screenshot)$", "^(otter-shot)$", "^(otter-rec)$",
    "^(otter-pick)$", "^(selection)$", "^(otter-launcher)$",
    "^(otter-wallpaper)$", "^(otter-overview)$", "^(otter-dock)$",
    "^(wayfreeze)$",
}
for _, ns in ipairs(no_anim) do zl.add_layer_no_animation_rule(ns) end
zl.add_layer_blur_rule("^(otter-polkit)$", 0.5)
zl.add_layer_animation_rule("^(otter-notifications)$", "slide right")
zl.add_layer_animation_rule("^(otter-osd)$", "slide bottom")

-- --------------------------------------------------------------------------
-- Split workspaces
-- --------------------------------------------------------------------------
local split = require("split_workspaces")
split.setup({ workspace_count = 5, monitor_priority = { "DP-1", "DP-3" }, enable_wrapping = false })

-- Set scrolling layout once at startup (after shell is fully ready)
-- Also map workspaces to monitors at startup (not on reload to avoid layout reset)
zl.on("startup", function()
    split.map_all()
    zl.set_layout("scrolling", 0.5)
end)

-- --------------------------------------------------------------------------
-- Window rules
-- --------------------------------------------------------------------------
-- Floating exceptions
zl.add_window_rule("app_id", "^(steamwebhelper)$", { float = true })
zl.add_window_rule("app_id", "^(steam_app_.*)$", false, false, false, true, true, "game")
zl.add_window_rule("app_id", "^(gamescope)$", { float = true })
zl.add_window_rule("app_id", "^(faugus)$", { float = true, idle_inhibit = true })
zl.add_window_rule("app_id", "^(mpv)$", { content = "video", idle_inhibit = true })
zl.add_window_rule("app_id", "^(foot)$", { decorate = false })

-- Launchers and dialogs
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
}
for _, r in ipairs(float_rules) do
    local opts = { float = true }
    if r.no_anim then opts.no_animation = true end
    zl.add_window_rule("app_id", r.id, opts)
end

zl.add_window_rule("title", "^(Sharing)$", { float = true })
zl.add_window_rule("title", "^(gsr ui)$", { no_animation = true })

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
-- Key bindings
-- --------------------------------------------------------------------------
local L = zl.MOD_LOGO
local S = zl.MOD_SHIFT
local A = zl.MOD_ALT
local C = zl.MOD_CTRL
local PR = 0xFFBD

-- Custom bind helper (mirrors Default Zoolander Config)
local named_keys = {
    space = zl.KEY_SPACE,
    tab = zl.KEY_TAB,
    ["return"] = zl.KEY_RETURN,
    escape = zl.KEY_ESCAPE,
    left = zl.KEY_LEFT,
    right = zl.KEY_RIGHT,
    up = zl.KEY_UP,
    down = zl.KEY_DOWN,
    print = 0xff61,
    delete = 0xff63,
    pgup = 0xff55,
    pgdn = 0xff56,
}
local function bind(keys, description, action, options)
    local modifiers = 0
    local key
    for token in keys:gmatch("[^+]+") do
        local value = token:match("^%s*(.-)%s*$"):lower()
        if value == "shift" then modifiers = modifiers + zl.MOD_SHIFT
        elseif value == "ctrl" or value == "control" then modifiers = modifiers + zl.MOD_CTRL
        elseif value == "alt" then modifiers = modifiers + zl.MOD_ALT
        elseif value == "super" or value == "logo" then modifiers = modifiers + zl.MOD_LOGO
        else key = value end
    end
    local keysym = named_keys[key] or (#key == 1 and string.byte(key))
    assert(keysym, "unknown key: " .. tostring(key))
    local merged = { description = description }
    for name, value in pairs(options or {}) do merged[name] = value end
    return zl.bind(modifiers, keysym, action, merged)
end

-- Mouse
zl.bind_mouse(L, 272, function() return zl.begin_move() end, { description = "Move Window" })

-- Hot corners (outer corners only)
zl.bind_hot_corner(0, zl.CORNER_TOP_LEFT, function() return zl.toggle_overview() end, { description = "Overview (hot corner)" })
zl.bind_hot_corner(0, zl.CORNER_TOP_RIGHT, function() return zl.toggle_overview() end, { description = "Overview (hot corner)" })

-- Core
bind("SUPER + Return", "Terminal", function() return zl.exec_command("otter-term") end)

bind("SUPER + Space", "Launcher", function() return zl.exec_command("otter-launcher") end)
bind("SUPER + Q", "Close Window", function() return zl.close_window() end)
bind("SUPER + B", "Firefox", function() return zl.exec_command("firefox") end)
local col_width_state = 1
bind("SUPER + F", "Toggle Column Width", function()
    if col_width_state == 1 then
        col_width_state = 0.5
        zl.set_scrolling({ width_presets = {0.5} })
        zl.cycle_column_width("next")
        zl.set_scrolling({ width_presets = {0.25, 0.50, 0.75, 1} })
    else
        col_width_state = 1
        zl.set_scrolling({ width_presets = {1} })
        zl.cycle_column_width("next")
        zl.set_scrolling({ width_presets = {0.25, 0.50, 0.75, 1} })
    end
end)
bind("SUPER + V", "Float Window", function() return zl.toggle_floating() end)

bind("SUPER + Tab", "Overview", function() return zl.toggle_overview() end)

-- Apps
bind("SUPER + M", "System Monitor", function() return zl.exec_command("otter-monitor") end)
bind("SUPER + SHIFT + F", "Nemo Files", function() return zl.exec_command("nemo") end)

-- Focus direction
for _, dir in ipairs({ "left", "right", "up", "down" }) do
    bind("SUPER + " .. dir, "Focus " .. dir, function() return zl.focus_direction(dir) end)
end



-- Workspaces
for i = 1, 9 do
    local name = tostring(i)
    bind("SUPER + " .. name, "Workspace " .. name, split.workspace(name))
    bind("SUPER + CTRL + " .. name, "Move to Workspace " .. name, function() return zl.move_window_workspace(name, false) end)
end
bind("SUPER + 0", "Workspace 10", split.workspace("10"))
bind("SUPER + CTRL + 0", "Move to Workspace 10", function() return zl.move_window_workspace("10", false) end)

-- Cycle workspaces (scroll)
zl.bind_axis(L, zl.AXIS_DOWN, split.cycle_workspaces("next"), { description = "Next Workspace" })
zl.bind_axis(L, zl.AXIS_UP, split.cycle_workspaces("prev"), { description = "Previous Workspace" })
bind("SUPER + pgup", "Previous Workspace", split.cycle_workspaces("prev"))
bind("SUPER + pgdn", "Next Workspace", split.cycle_workspaces("next"))

-- Layout
bind("SUPER + ALT + Return", "Primary Action", function() return zl.layout("primary") end)
bind("SUPER + ALT + Tab", "Next Focus Region", function() return zl.layout("region", "next") end)
bind("SUPER + ALT + SHIFT + Tab", "Previous Focus Region", function() return zl.layout("region", "prev") end)
bind("SUPER + CTRL + Return", "Inspect Window", function() return zl.layout("inspect") end)
bind("SUPER + CTRL + Space", "Layout Commands", function() return zl.layout("commands") end)
bind("SUPER + CTRL + =", "Zoom In", function() return zl.layout("zoom", 1) end)
bind("SUPER + CTRL + -", "Zoom Out", function() return zl.layout("zoom", -1) end)
bind("SUPER + CTRL + 0", "Reset Zoom", function() return zl.layout("zoom", 0) end)

-- Move column left/right (same workspace)
bind("SUPER + CTRL + left", "Move Column Left", function() return split.move_column("left")() end)
bind("SUPER + CTRL + right", "Move Column Right", function() return split.move_column("right")() end)
-- Move column to prev/next workspace
bind("SUPER + CTRL + up", "Move Column to Prev Workspace", function() return split.move_column_to_workspace("-1")() end)
bind("SUPER + CTRL + down", "Move Column to Next Workspace", function() return split.move_column_to_workspace("+1")() end)

-- Monitor focus
bind("SUPER + SHIFT + left", "Focus Monitor Left", function() return zl.focus_monitor("left") end)
bind("SUPER + SHIFT + right", "Focus Monitor Right", function() return zl.focus_monitor("right") end)

-- Switch focus to prev/next workspace
bind("SUPER + up", "Previous Workspace", function() return split.workspace("-1") end)
bind("SUPER + down", "Next Workspace", function() return split.workspace("+1") end)
-- Move column to adjacent monitor
bind("SUPER + SHIFT + CTRL + left", "Move Column to Monitor Left", function() return split.move_column_to_monitor("left")() end)
bind("SUPER + SHIFT + CTRL + right", "Move Column to Monitor Right", function() return split.move_column_to_monitor("right")() end)

-- Column width toggle: 25% → 50% → 75% → 100%
bind("SUPER + R", "Cycle Column Width", function() return zl.cycle_column_width("next") end)

-- Media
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

-- Screenshot (save to ~/Pictures/Screenshots/ with date/time + copy to clipboard)
local function screenshot(flags)
    local cmd = 'mkdir -p "$HOME/Pictures/Screenshots" && '
        .. 'FILE="$HOME/Pictures/Screenshots/screenshot-$(date +%Y-%m-%d_%H-%M-%S).png" && '
        .. 'otter-screenshot ' .. flags .. ' --output "$FILE" && '
        .. 'wl-copy --type image/png < "$FILE"'
    return zl.exec_command(cmd)
end
bind("Print", "Screenshot (freeze)", function() return screenshot("--freeze") end)
bind("CTRL + Print", "Save Screenshot", function() return screenshot("") end)
bind("SHIFT + Print", "Fullscreen Screenshot", function() return screenshot("--fullscreen") end)
bind("CTRL + SHIFT + Print", "Fullscreen Screenshot (freeze)", function() return screenshot("--freeze --fullscreen") end)

-- System
bind("SUPER + CTRL + H", "Toggle HDR", function() return zl.toggle_hdr() end)
bind("SUPER + CTRL + F", "Fullscreen", function() return zl.toggle_fullscreen() end)
bind("SUPER + SHIFT + Q", "Log Out", function() return zl.exec_command("otter-logout") end)
zl.bind(zl.MOD_CTRL + zl.MOD_ALT, 0xffff, function() return zl.exec_command("otter-logout") end, { description = "Log Out (Ctrl+Alt+Del)" })
bind("SUPER + CTRL + Escape", "Reload Config", function()
    return zl.exec_command("zoolanderctl reload && otter-osd message 'Config reloaded'")
end)

-- --------------------------------------------------------------------------
-- Startup
-- --------------------------------------------------------------------------
zl.on("startup", function()
    zl.exec_command("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    zl.exec_command("dbus-update-activation-environment --systemd DISPLAY WAYLAND_DISPLAY")
    zl.exec_command("systemctl --user import-environment DISPLAY WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    zl.exec_command("xdg-user-dirs-update &")
    zl.exec_command("test -e /live/filesystem.squashfs || otter-pkg &")
    zl.exec_command("dconf write /org/gnome/desktop/interface/cursor-size 24 &")
    zl.exec_command("gsettings set org.cinnamon.desktop.default-applications.terminal exec otter-term &")
    zl.exec_command("test -e /live/filesystem.squashfs && otter-installer &")
    zl.exec_command("test -e /live/filesystem.squashfs || (otter-first-setup --if-pending && otter-welcome --at-login) &")
    for _, cmd in ipairs({
        "/usr/libexec/otter-files-session",
        "otter-wallpaper", "otter-osd", "otter-notifications",
        "otter-polkit", "otter-idle", "otter-theme-gen",
        "otter-weather --watch 900 --write-cache",
        "otter-search", "otter-clip daemon", "otter-bar",
    }) do
        zl.exec_command(cmd .. " &")
    end
end)