# Example Config

The starter config Zoolander ships and copies into place on first start, file by file, and the built-in emergency config.

Zoolander ships a commented starter config in `/usr/share/zoolander/config`. On first start it copies the starter into `~/.config/zoolander/`, so this is the config you begin with.

The starter keeps the emergency config's bindings and startup programs, and shows every window rule action, per-output HDR and an HDR toggle bind by example. Uncomment a line to use it.

The [Zoolander repository](https://git.pika-os.com/otter-shell/zoolander) keeps the starter in `config/starter`. It also has the author's own desktop config in `config/ferreo`, with a `split_workspaces.lua` module that gives each monitor its own numbered set of workspaces.

## File layout

```
~/.config/zoolander/
├── init.lua       layouts, input, looks and animations, then requires the other files
├── monitors.lua   outputs: modes, positions, scale, HDR and VRR
├── keybinds.lua   keyboard and mouse bindings
├── windows.lua    window and layer rules
└── exec.lua       programs started with the session
```

All the files sit in the config directory itself, so saving any of them reloads the config. A file you delete comes back from the starter on the next start without an `init.lua`. Zoolander never overwrites a file that exists.

## Shell profile fragments

Before your own files, `init.lua` loads `shell/keybinds.lua`, `shell/windows.lua` and `shell/exec.lua` when they exist. A shell profile from `pika-shell-profiles` installs them. Because they load first, a binding or rule of yours replaces the profile's. A fragment that exists but fails stops the config, so its error is reported. Without `shell/exec.lua`, `init.lua` starts `otter-wallpaper` and `otter-bar` itself.

Saving a file under `shell/` does not reload the config. Run `zoolanderctl reload`.

## The rule helper

`windows.lua` writes its floating rules through a local `rule` function. It takes the actions in the order of the positional form of `zl.add_window_rule`, and its parameters are named after the actions:

```lua
local function rule(match, pattern, float, dim_around, no_animation, idle_inhibit, fullscreen, content, border_size, rounding, shadow, decorate, workspace, follow, confine_cursor, force_game_hdr)
    zl.add_window_rule(match, pattern, float or false, dim_around or false, no_animation or false, idle_inhibit or false, fullscreen or false, content, border_size, rounding, shadow, decorate, workspace, follow or false, confine_cursor or false, force_game_hdr or false)
end

rule("app_id", "^(zoolander-settings)$", true)
```

Leave out trailing arguments you do not need. Because the parameter names are the action names, [Zoolander Settings](https://docs.otter-shell.org/zoolander/configuring/settings-app) can read, edit and delete rules written through the helper, and writes new rules through it.

## init.lua

```lua
-- Zoolander config.
--
-- Zoolander copied this directory from its starter config on first start. The
-- files are yours: edit them, or let zoolander-settings edit them. Zoolander
-- never overwrites a file here; delete one and the next start without an
-- init.lua copies the starter's version back.
--
-- Saving init.lua or one of the .lua files beside it reloads the whole config.
-- A reload that fails leaves the previous config running, so a typo cannot
-- lock you out. `zoolanderctl reload` reloads by hand, which edits below a
-- subdirectory (such as shell/) need. Every `zl` function is described in
-- docs/LUA-API.md, and `zoolander --config-schema` lists every setting.
--
-- The config is split across files the way most setups grow:
--   monitors.lua  outputs: modes, positions, scale, HDR and VRR
--   keybinds.lua  keyboard and mouse bindings
--   windows.lua   window and layer rules
--   exec.lua      programs started with the session

-- Keyboard ---------------------------------------------------------------

zl.set_keyboard({
    layout = "us",
    repeat_rate = 50,
    repeat_delay = 300,
    numlock = true,
    -- layout = "gb",
    -- options = "caps:escape",
})

-- Pointer --------------------------------------------------------------

zl.set_pointer({
    accel_profile = "flat",
    sensitivity = 0,
    follow_mouse = "click",
})

-- Looks ----------------------------------------------------------------------

zl.set_window_style({
    gaps_in = 4,
    gaps_out = 8,
    border_size = 2,
    active_border = "#7aa2f7",
    inactive_border = "#414868",
    rounding = 10,
})

-- Server-side titlebars. follow_theme takes colours and fonts from the Otter
-- theme.
zl.set_ssd(false)
-- zl.set_ssd({ enabled = true, follow_theme = true, floating_workspaces_only = true })

zl.set_blur({ enabled = false })
-- zl.set_blur({ enabled = true, size = 8, passes = 2 })

-- Animations -----------------------------------------------------------------

-- One duration and easing for every animation first, then per-animation
-- overrides. Leaves: windows_in, windows_out, windows_move, fade, layers,
-- workspaces, camera, layout and windows_minimize.
zl.set_animations({ enabled = true, duration = 200, easing = "ease_out_cubic" })
zl.set_animation_leaf("windows_in", { duration = 220, easing = "ease_out_cubic", style = "popin", percent = 80 })
zl.set_animation_leaf("workspaces", { duration = 250, easing = "ease_in_out_cubic", style = "slide" })

-- A curve that overshoots and settles back:
-- zl.set_animation_leaf("windows_move", { duration = 300, curve = { x1 = 0.34, y1 = 1.56, x2 = 0.64, y2 = 1 } })

-- Turn every animation off:
-- zl.set_animations_enabled(false)

-- Shell profile --------------------------------------------------------------

-- A shell profile (pika-shell-profiles) installs its bindings, rules and
-- startup programs into shell/. Each fragment is optional; they load before
-- your own files so that a binding or rule of yours replaces theirs. A
-- fragment that is there but fails still stops the config, so its error is
-- reported rather than silently skipped.
local function optional(name)
    local ok, err = pcall(require, name)
    if not ok and not tostring(err):find("not found", 1, true) then
        error(err, 0)
    end
    return ok
end

optional("shell.keybinds")
optional("shell.windows")
local shell_starts_programs = optional("shell.exec")

require("monitors")
require("keybinds")
require("windows")
require("exec")

-- Without a shell profile, start Otter's wallpaper and bar.
if not shell_starts_programs then
    zl.on("startup", function()
        zl.exec_command("otter-wallpaper")
        zl.exec_command("otter-bar")
    end)
end
```

## monitors.lua

```lua
-- Outputs: mode, position, scale, and how each presents (VRR, HDR).
--
-- Without a rule an output keeps the mode the driver picks and is placed
-- automatically. `zoolanderctl monitors` lists the connector names (DP-1,
-- HDMI-A-1, eDP-1) and the modes each output offers.

-- Presentation for every output. A field in an output's rule below beats it.
--   vrr: "off", "always", "fullscreen" (while one window covers the output)
--        or "fullscreen_game" (only while that window is a game)
--   hdr: "off", "auto" (while HDR content is on screen) or "always"
zl.set_presentation({
    vrr = "off",
    hdr = "auto",
    allow_tearing = false,
})

-- One rule per output. Every field is optional; leave one out to keep what
-- the output has now.
-- zl.output_rule({
--     output = "DP-1",
--     width = 2560, height = 1440, refresh = 165,  -- all three or none
--     x = 0, y = 0,                                -- top-left, in logical pixels
--     scale = 1,
--     vrr = "fullscreen_game",
--     hdr = "auto",
-- })
```

See [Monitors](08-monitors.md) for every `zl.output_rule` field.

## keybinds.lua

```lua
-- Keyboard and mouse bindings.
--
-- zl.bind(modifiers, key, function, options). Modifiers are zl.MOD_LOGO
-- (Super), zl.MOD_SHIFT, zl.MOD_CTRL and zl.MOD_ALT, added together. A key
-- is one character ("q"), a zl.KEY_* constant or a numeric XKB keysym. The
-- description shows in key cheat sheets. options.locked keeps a binding
-- working on the lock screen; options.repeating repeats it while held.
-- Binding a key again replaces the earlier binding.

local SUPER, SHIFT = zl.MOD_LOGO, zl.MOD_SHIFT

zl.bind(SUPER, zl.KEY_RETURN, function() zl.exec_command("otter-term") end, { description = "Terminal" })
zl.bind(SUPER, "d", function() zl.exec_command("otter-launcher") end, { description = "Application launcher" })
zl.bind(SUPER, "q", function() zl.close_window() end, { description = "Close window" })
zl.bind(SUPER, "f", function() zl.toggle_fullscreen() end, { description = "Fullscreen" })
zl.bind(SUPER, "v", function() zl.toggle_floating() end, { description = "Float window" })
zl.bind(SUPER, zl.KEY_TAB, function() zl.toggle_overview() end, { description = "Overview" })
zl.bind(SUPER + SHIFT, "q", function() zl.exec_command("otter-logout") end, { description = "Log out" })

-- Focus with Super+arrow; move the window with Super+Shift+arrow.
for _, direction in ipairs({ "left", "right", "up", "down" }) do
    local key = zl["KEY_" .. direction:upper()]
    zl.bind(SUPER, key, function() zl.focus_direction(direction) end, { description = "Focus " .. direction })
    zl.bind(SUPER + SHIFT, key, function() zl.move_window_direction(direction) end, { description = "Move window " .. direction })
end

-- Super+1..9 shows that workspace; Super+Shift+1..9 sends the window there.
for i = 1, 9 do
    local name = tostring(i)
    zl.bind(SUPER, name, function() zl.workspace(name) end, { description = "Workspace " .. name })
    zl.bind(SUPER + SHIFT, name, function() zl.move_window_workspace(name) end, { description = "Move to Workspace " .. name })
end

-- Workspace cycle
zl.bind(SUPER + zl.MOD_CTRL, zl.KEY_LEFT, function() zl.cycle_workspaces("prev") end)
zl.bind(SUPER + zl.MOD_CTRL, zl.KEY_RIGHT, function() zl.cycle_workspaces("next") end)
zl.bind_axis(SUPER, zl.AXIS_LEFT, function() zl.cycle_workspaces("prev") end)
zl.bind_axis(SUPER, zl.AXIS_RIGHT, function() zl.cycle_workspaces("next") end)

-- HDR toggle
zl.bind(SUPER + zl.MOD_CTRL, "h", function() zl.toggle_hdr() end)
```

See [Binds](06-binds.md) and [Dispatchers](07-dispatchers.md).

## windows.lua

```lua
-- Window and layer rules.
--
-- zl.add_window_rule(match, pattern, actions) applies actions to the windows
-- it matches. match is "app_id", "title" or "tag" (`zoolanderctl clients`
-- shows each window's). pattern is an exact name, or ^(...)$ in which .* is
-- the only wildcard and \ escapes the next character. Every rule that
-- matches contributes: on/off actions add up, and for single values (content,
-- workspace, sizes) the later rule wins.

-- A helper keeps a run of similar rules short. It takes the actions in the
-- order zl.add_window_rule's positional form does, and its parameters are
-- named after the actions, which lets zoolander-settings edit and delete the
-- rules written through it. Leave out trailing arguments you don't need.
local function rule(match, pattern, float, dim_around, no_animation, idle_inhibit, fullscreen, content, border_size, rounding, shadow, decorate, workspace, follow, confine_cursor, force_game_hdr)
    zl.add_window_rule(match, pattern, float or false, dim_around or false, no_animation or false, idle_inhibit or false, fullscreen or false, content, border_size, rounding, shadow, decorate, workspace, follow or false, confine_cursor or false, force_game_hdr or false)
end

-- Dialog-like apps float: settings, the portal's file picker, volume control
-- and network connections.
rule("app_id", "^(zoolander-settings)$", true)
rule("app_id", "^(xdg-desktop-portal-gtk)$", true)
rule("app_id", "^(com.saivert.pwvucontrol)$", true)
rule("app_id", "^(org.pulseaudio.pavucontrol)$", true)
rule("app_id", "^(nm-connection-editor)$", true)

-- Steam games and gamescope count as games, which vrr = "fullscreen_game"
-- in monitors.lua goes by.
zl.add_window_rule("app_id", "^(steam_app_.*)$", { content = "game" })
zl.add_window_rule("app_id", "^(gamescope)$", { content = "game" })
-- mpv is video, and keeps the screen awake while it is open.
zl.add_window_rule("app_id", "^(mpv)$", { content = "video", idle_inhibit = true })
zl.add_window_rule("title", "^(Picture-in-Picture)$", { float = true })

-- Every window rule action, by example:
--
-- zl.add_window_rule("app_id", "^(org.gnome.Calculator)$", {
--     float = true,            -- open floating, at the size the app asks for
--     dim_around = true,       -- dim everything else while it is open
--     no_animation = true,     -- open and close without animating
--     idle_inhibit = true,     -- keep the screen awake while it is open
--     fullscreen = true,       -- open fullscreen
--     content = "photo",       -- "none", "photo", "video" or "game"
--     border_size = 0,         -- 0..64, over zl.set_window_style's
--     rounding = 0,            -- 0..128, over zl.set_window_style's
--     shadow = false,          -- true or false over the global shadow
--     decorate = false,        -- true or false over the global decoration
--     workspace = "2",         -- open on workspace 2
--     follow = true,           -- also switch to workspace 2
--     confine_cursor = true,   -- confine cursor to the window
--     force_game_hdr = true,   -- force HDR for this window
-- })

-- DXVK_HDR=1 in their launch options (DXVK_HDR=1 %command% in Steam, or
-- PROTON_ENABLE_HDR=1 with GE-Proton): DXVK's Windows side only reads the
-- environment the game started with. Set the game's paper white to about
-- 100 nits.
-- zl.add_window_rule("app_id", "^(steam_app_.*)$", { force_game_hdr = true })
--
-- Match the tag a Wayland app gives a window (xdg-toplevel-tag):
-- zl.add_window_rule("tag", "^(settings)$", { float = true })

-- Layer rules, for bars, launchers and notifications by their namespace:
-- zl.add_layer_blur_rule("^(otter-bar)$", 0.2)          -- blur behind, ignoring alpha below 0.2
-- zl.add_layer_no_animation_rule("^(otter-launcher)$")  -- show and hide at once
-- zl.add_layer_animation_rule("^(otter-notifications)$", "slide right")
```

Inside `^(...)$`, `.*` is the only wildcard and `\` escapes one character. In a Lua string you write that backslash as `\\`. See [Window rules](11-window-rules.md).

## exec.lua

```lua
-- Programs started with the session.
--
-- A startup handler runs once, when the compositor is ready; it does not run
-- again on a reload. zl.exec_command runs its command with /bin/sh. Otter's
-- wallpaper and bar start from init.lua unless a shell profile starts its own.

zl.on("startup", function()
    -- zl.exec_command("nm-applet --indicator")
end)

-- Variables for every program started after this, such as a cursor theme:
-- zl.set_env("XCURSOR_THEME", "Adwaita")
-- zl.set_env("XCURSOR_SIZE", "24")
```

## The emergency config

Zoolander runs this built-in config when the config fails to load at startup, or when `init.lua` is missing and no starter config is installed. It is useful as the smallest config that gives you a working session:

```lua
zl.set_layout("dwindle", 0.6, 1)
zl.set_keyboard({ repeat_rate = 50, repeat_delay = 300, numlock = true })
zl.set_pointer({ accel_profile = "flat", follow_mouse = 2 })
zl.set_presentation({ allow_tearing = false, immediate_fullscreen = false, vrr = 0, direct_scanout = false, hdr = "off" })
zl.set_ssd(false)
zl.set_blur({ enabled = false })
zl.set_animations_enabled(false)
zl.bind(zl.MOD_LOGO, zl.KEY_RETURN, function() return zl.exec_command("otter-term") end)
zl.bind(zl.MOD_LOGO, string.byte("d"), function() return zl.exec_command("otter-launcher") end)
zl.bind(zl.MOD_LOGO, string.byte("q"), function() return zl.close_window() end)
zl.bind(zl.MOD_LOGO, string.byte("f"), function() return zl.toggle_fullscreen() end)
zl.bind(zl.MOD_LOGO + zl.MOD_SHIFT, string.byte("q"), function() return zl.exec_command("otter-logout") end)
zl.bind(zl.MOD_LOGO, string.byte("1"), function() return zl.workspace("1") end)
zl.bind(zl.MOD_LOGO, string.byte("2"), function() return zl.workspace("2") end)
zl.bind(zl.MOD_LOGO, string.byte("3"), function() return zl.workspace("3") end)
zl.bind(zl.MOD_LOGO, string.byte("4"), function() return zl.workspace("4") end)
zl.bind(zl.MOD_LOGO, string.byte("5"), function() return zl.workspace("5") end)
zl.on("startup", function() zl.exec_command("otter-wallpaper"); zl.exec_command("otter-bar") end)
```

If you do not use Otter Shell, replace `otter-term`, `otter-launcher` and `otter-logout` with your own terminal, launcher and logout command when you copy it.
