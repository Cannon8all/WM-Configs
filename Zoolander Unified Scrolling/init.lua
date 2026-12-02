-- Zoolander Config — Unified Single-File
-- Performance-focused, scrolling layout

-- --------------------------------------------------------------------------
-- Monitors — EDIT THESE FOR YOUR SETUP
-- --------------------------------------------------------------------------
-- Monitor names are auto-detected from your connected displays.
-- Only change the section below if you want a specific resolution/refresh
-- rate that differs from your monitor's preferred mode.
--
-- To find your monitor names, run:
--   zoolanderctl monitors
-- Look for the "name" field (e.g. DP-1, HDMI-A-1, eDP-1, etc.)
--
-- To disable custom modes and let each monitor use its preferred mode,
-- set use_preferred = true for all monitors below (or leave the list empty).

local monitor_overrides = {
    {
        output = "DP-1",
        width = 2560,
        height = 1440,
        refresh = 165,
    },
}

-- Apply monitor overrides (empty list = use each monitor's preferred mode)
for _, m in ipairs(monitor_overrides) do
    zl.output_rule(m)
end

-- Monitor priority order — edit if your ports differ
-- First monitor gets workspaces 1-5, second gets 6-10, etc.
local monitor_priority = { "DP-1", "DP-3" }

-- --------------------------------------------------------------------------
-- Layout
-- --------------------------------------------------------------------------
zl.set_layout("scrolling", 0.5)
zl.set_scrolling({
    width_presets = { 0.25, 0.50, 0.75, 0.999 },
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
split.setup({ workspace_count = 5, monitor_priority = monitor_priority, enable_wrapping = false })

-- Map workspaces to monitors at startup + force layout
zl.on("startup", function()
    split.map_all()
    zl.set_layout("scrolling", 0.5)
end)

-- Force scrolling layout on all workspaces on reload
zl.on("config_reloaded", function()
    zl.set_layout("scrolling", 0.5)
    -- DP-1 gets 1-5, DP-3 gets 6-10 (based on monitor_priority order)
    local workspace_ranges = {}
    local offset = 1
    for _, name in ipairs(monitor_priority) do
        workspace_ranges[name] = { offset, offset + split.get_amount_of_workspaces() - 1 }
        offset = offset + split.get_amount_of_workspaces()
    end
    for i = 0, zl.monitor_count() - 1 do
        local info = zl.monitor_info(i)
        if info and workspace_ranges[info.name] then
            local first, last = workspace_ranges[info.name][1], workspace_ranges[info.name][2]
            for ws = first, last do
                zl.set_workspace_layout(tostring(ws), "scrolling", 0.5)
            end
        end
    end
end)

-- --------------------------------------------------------------------------
-- Window rules
-- --------------------------------------------------------------------------
-- Floating exceptions
zl.add_window_rule("app_id", "^(steamwebhelper)$", { float = true })
zl.add_window_rule("app_id", "^(steam_app_.*)$", { idle_inhibit = true, fullscreen = true, content = "game" })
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
local PR = 0xff61

-- Mouse
zl.bind_mouse(L, 272, function() return zl.begin_move() end, { description = "Move Window" })

-- Hot corners (outer corners only)
zl.bind_hot_corner(0, zl.CORNER_TOP_LEFT, function() return zl.toggle_overview() end, { description = "Overview (hot corner)" })
zl.bind_hot_corner(0, zl.CORNER_TOP_RIGHT, function() return zl.toggle_overview() end, { description = "Overview (hot corner)" })

-- Core
zl.bind(L, zl.KEY_RETURN, function() return zl.exec_command("otter-term") end, { description = "Terminal" })

zl.bind(L, zl.KEY_SPACE, function() return zl.exec_command("otter-launcher") end, { description = "Launcher" })
zl.bind(L, "q", function() return zl.close_window() end, { description = "Close Window" })
zl.bind(L, "b", function() return zl.exec_command("firefox") end, { description = "Firefox" })
local col_width_state = 1
zl.bind(L, "f", function()
    if col_width_state == 1 then
        col_width_state = 0.5
        zl.set_scrolling({ width_presets = {0.5} })
        zl.cycle_column_width("next")
        zl.set_scrolling({ width_presets = {0.25, 0.50, 0.75, 0.999} })
    else
        col_width_state = 1
        zl.set_scrolling({ width_presets = {0.999} })
        zl.cycle_column_width("next")
        zl.set_scrolling({ width_presets = {0.25, 0.50, 0.75, 0.999} })
    end
end, { description = "Toggle Column Width" })
zl.bind(L, "v", function() return zl.toggle_floating() end, { description = "Float Window" })
zl.bind(L, "a", function() return zl.toggle_pin() end, { description = "Pin Window" })
zl.bind(L, zl.KEY_TAB, function() return zl.toggle_overview() end, { description = "Overview" })

-- Apps
zl.bind(L, "m", function() return zl.exec_command("otter-monitor") end, { description = "System Monitor" })
zl.bind(L + S, "f", function() return zl.exec_command("nemo") end, { description = "Nemo Files" })

-- Focus direction
for _, dir in ipairs({ "left", "right", "up", "down" }) do
    local key = zl["KEY_" .. dir:upper()]
    zl.bind(L, key, function() return zl.focus_direction(dir) end, { description = "Focus " .. dir })
end



-- Workspaces
for i = 1, 9 do
    local name = tostring(i)
    zl.bind(L, name, function() return zl.workspace(name) end, { description = "Workspace " .. name })
    zl.bind(L + S, name, function() return zl.move_window_workspace(name) end, { description = "Move to Workspace " .. name })
end
zl.bind(L, "0", function() return zl.workspace("10") end, { description = "Workspace 10" })
zl.bind(L + S, "0", function() return zl.move_window_workspace("10") end, { description = "Move to Workspace 10" })

-- Cycle workspaces (scroll)
zl.bind_axis(L, zl.AXIS_DOWN, split.cycle_workspaces("next"), { description = "Next Workspace" })
zl.bind_axis(L, zl.AXIS_UP, split.cycle_workspaces("prev"), { description = "Previous Workspace" })

-- Layout (spatial-only actions, no-ops in scrolling)
-- zl.bind(L + A, zl.KEY_RETURN, function() return zl.layout("primary") end, { description = "Primary Action" })
-- zl.bind(L + A, zl.KEY_TAB, function() return zl.layout("region", "next") end, { description = "Next Focus Region" })
-- zl.bind(L + A + S, zl.KEY_TAB, function() return zl.layout("region", "prev") end, { description = "Previous Focus Region" })
-- zl.bind(L + C, zl.KEY_RETURN, function() return zl.layout("inspect") end, { description = "Inspect Window" })
-- zl.bind(L + C, zl.KEY_SPACE, function() return zl.layout("commands") end, { description = "Layout Commands" })
-- zl.bind(L + C, string.byte("="), function() return zl.layout("zoom", 1) end, { description = "Zoom In" })
-- zl.bind(L + C, string.byte("-"), function() return zl.layout("zoom", -1) end, { description = "Zoom Out" })
-- zl.bind(L + C, string.byte("0"), function() return zl.layout("zoom", 0) end, { description = "Reset Zoom" })

-- Move column left/right (same workspace)
zl.bind(L + C, zl.KEY_LEFT, function() return split.move_column("left")() end, { description = "Move Column Left" })
zl.bind(L + C, zl.KEY_RIGHT, function() return split.move_column("right")() end, { description = "Move Column Right" })
-- Move column to prev/next workspace
zl.bind(L + C, zl.KEY_UP, function() return split.move_column_to_workspace("-1")() end, { description = "Move Column to Prev Workspace" })
zl.bind(L + C, zl.KEY_DOWN, function() return split.move_column_to_workspace("+1")() end, { description = "Move Column to Next Workspace" })

-- TEMP: Mirror focused output
zl.bind(L + C, "e", function()
    return zl.exec_command(
        "wl-mirror $(zoolanderctl monitors-json | tail -1 | jq -r '.outputs[] | select(.focused == true) | .name')"
    )
end, { description = "TEMP: Mirror Focused Output" })

-- Monitor focus
zl.bind(L + S, zl.KEY_LEFT, function() return zl.focus_monitor("left") end, { description = "Focus Monitor Left" })
zl.bind(L + S, zl.KEY_RIGHT, function() return zl.focus_monitor("right") end, { description = "Focus Monitor Right" })

-- Switch focus to prev/next workspace
zl.bind(L, zl.KEY_UP, function() return split.workspace("-1") end, { description = "Previous Workspace" })
zl.bind(L, zl.KEY_DOWN, function() return split.workspace("+1") end, { description = "Next Workspace" })
-- Move column to adjacent monitor
zl.bind(L + S + zl.MOD_CTRL, zl.KEY_LEFT, function() return split.move_column_to_monitor("left")() end, { description = "Move Column to Monitor Left" })
zl.bind(L + S + zl.MOD_CTRL, zl.KEY_RIGHT, function() return split.move_column_to_monitor("right")() end, { description = "Move Column to Monitor Right" })

-- Column width toggle: 25% → 50% → 75% → 100%
zl.bind(L, "r", function() return zl.cycle_column_width("next") end, { description = "Cycle Column Width" })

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
zl.bind(0, PR, function() return screenshot("--freeze") end, { description = "Screenshot (freeze)" })
zl.bind(C, PR, function() return screenshot("") end, { description = "Save Screenshot" })
zl.bind(S, PR, function() return screenshot("--fullscreen") end, { description = "Fullscreen Screenshot" })
zl.bind(S + C, PR, function() return screenshot("--freeze --fullscreen") end, { description = "Fullscreen Screenshot (freeze)" })

-- System
zl.bind(L + C, "h", function() return zl.toggle_hdr() end, { description = "Toggle HDR" })
zl.bind(L + C, "f", function() return zl.toggle_fullscreen() end, { description = "Fullscreen" })
zl.bind(L + S, "q", function() return zl.exec_command("otter-logout") end, { description = "Log Out" })
zl.bind(C + A, 0xffff, function() return zl.exec_command("otter-logout") end, { description = "Log Out (Ctrl+Alt+Del)" })
zl.bind(L + C, zl.KEY_ESCAPE, function()
    return zl.exec_command("zoolanderctl reload && otter-osd message 'Config reloaded'")
end, { description = "Reload Config" })

-- --------------------------------------------------------------------------
-- Startup
-- --------------------------------------------------------------------------
zl.on("startup", function()
    zl.exec_command("dbus-update-activation-environment --systemd WAYLAND_DISPLAY DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE XDG_SESSION_DESKTOP")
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
