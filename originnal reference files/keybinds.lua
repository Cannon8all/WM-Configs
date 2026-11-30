local split = require("split_workspaces")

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
    xf86calculator = 0x1008ff1d,
    xf86audioplay = 0x1008ff14,
    xf86audiostop = 0x1008ff15,
    xf86audioprev = 0x1008ff16,
    xf86audionext = 0x1008ff17,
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

local function command(value)
    return function() return zl.exec_command(value) end
end

local locked = { locked = true }

zl.bind_mouse(zl.MOD_LOGO, 272, function() return zl.begin_move() end, { description = "Move Window" })
zl.bind_mouse(zl.MOD_LOGO, 273, function() return zl.begin_resize() end, { description = "Resize Window" })
-- Super+wheel zooms a Canvas; elsewhere it switches workspace.
local layouts = require("layouts")
zl.bind_axis(zl.MOD_LOGO, zl.AXIS_DOWN, layouts.zoom_or(-1, split.cycle_workspaces("next")), { description = "Next Workspace / Zoom Out" })
zl.bind_axis(zl.MOD_LOGO, zl.AXIS_UP, layouts.zoom_or(1, split.cycle_workspaces("prev")), { description = "Previous Workspace / Zoom In" })

bind("SUPER + SHIFT + B", "Chromium", command("chromium"))
bind("SUPER + Return", "Terminal", command("otter-term"))
bind("SUPER + SHIFT + Q", "Logout Menu", command("otter-logout"))
bind("SUPER + SHIFT + F", "File Manager", command("otter-files"))
bind("SUPER + T", "Toggle Transcription", command("otter-transcribectl toggle"))
bind("SUPER + Escape", "Reload Zoolander", command("zoolanderctl reload"))
bind("SUPER + Z", "Toggle Special Workspace", function() return zl.toggle_special_workspace("") end)
bind("SUPER + S", "Toggle Window Float", function() return zl.toggle_floating() end)
bind("SUPER + A", "Toggle Window Pin", function() return zl.toggle_pin() end)
bind("SUPER + Q", "Close Window", function() return zl.close_window() end)
bind("SUPER + F", "Toggle Fullscreen", function() return zl.toggle_fullscreen() end)
bind("SUPER + tab", "Show Overview", function() return zl.toggle_overview() end)

bind("XF86Calculator", "Calculator", command("otter-calc"))
bind("XF86AudioPlay", "Play/Pause", command("playerctl play-pause"), locked)
bind("XF86AudioStop", "Stop", command("playerctl stop"), locked)
bind("XF86AudioPrev", "Previous Track", command("playerctl previous"), locked)
bind("XF86AudioNext", "Next Track", command("playerctl next"), locked)

require("layouts").setup({
    split = split,
    announce = function(name)
        zl.exec_command("otter-osd message 'Layout: " .. name .. "'")
    end,
})
bind("SUPER + CTRL + left", "Previous Workspace", split.cycle_workspaces("prev"))
bind("SUPER + CTRL + right", "Next Workspace", split.cycle_workspaces("next"))
bind("SUPER + CTRL + up", "Focus Monitor Left", function() return zl.focus_monitor("left") end)
bind("SUPER + CTRL + down", "Focus Monitor Right", function() return zl.focus_monitor("right") end)
for index = 1, split.get_amount_of_workspaces() do
    local key = tostring(index)
    bind("SUPER + " .. key, "Workspace " .. key, split.workspace(key))
    bind("SUPER + SHIFT + " .. key, "Move Window to Workspace " .. key, split.move_to_workspace_silent(key))
end

bind("Print", "Screenshot (freeze)", command("otter-screenshot --freeze"))
bind("CTRL + Print", "Save Screenshot", command("otter-screenshot --output ~/Pictures/screenshot.png"))
bind("SHIFT + Print", "Fullscreen Screenshot", command("otter-screenshot --fullscreen"))
bind("CTRL + SHIFT + Print", "Fullscreen Screenshot (freeze)", command("otter-screenshot --freeze --fullscreen"))

-- Media, OSD and launcher binds from the pika-shell-profile fragment.
require("shell.keybinds")
