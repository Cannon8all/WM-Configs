# Binds

A bind connects a key, mouse button, scroll direction or screen corner, plus a set of modifiers, to a Lua function.

## Making binds

```lua
zl.bind(modifiers, key, callback [, options]) -> id
zl.bind_mouse(modifiers, button, callback [, options]) -> id
zl.bind_axis(modifiers, axis, callback [, options]) -> id
zl.bind_hot_corner(modifiers, corner, callback [, options]) -> id
zl.bind_global_shortcut(modifiers, key, app_id, id [, options]) -> id
```

### Bind options

```lua
zl.bind(0, 0x1008ff13, function()
    zl.exec_command("otter-osd volume-up 5")
end, { locked = true, repeating = true, description = "Volume up" })
```

| Option | Description |
|---|---|
| `locked` | Binding works on the lock screen. |
| `repeating` | Repeats while held. |
| `description` | Text shown in key cheat sheets. |

## Keys and keysyms

### Binding by name

```lua
local named_keys = {
    space = zl.KEY_SPACE, tab = zl.KEY_TAB, ["return"] = zl.KEY_RETURN,
    escape = zl.KEY_ESCAPE, left = zl.KEY_LEFT, right = zl.KEY_RIGHT,
    up = zl.KEY_UP, down = zl.KEY_DOWN, print = 0xff61,
    xf86audioraisevolume = 0x1008ff13, xf86audiolowervolume = 0x1008ff11,
    xf86audiomute = 0x1008ff12,
}

local function bind(description, action, options)
    local modifiers = 0
    local key
    for token in description:gmatch("[^+]+") do
        local value = token:match("^%s*(.-)%s*$"):lower()
        if value == "shift" then modifiers = modifiers + zl.MOD_SHIFT
        elseif value == "ctrl" or value == "control" then modifiers = modifiers + zl.MOD_CTRL
        elseif value == "alt" then modifiers = modifiers + zl.MOD_ALT
        elseif value == "super" or value == "logo" then modifiers = modifiers + zl.MOD_LOGO
        else key = value end
    end
    local keysym = named_keys[key] or ( == 1 and string.byte(key))
    assert(keysym, "unknown key: " .. tostring(key))
    return zl.bind(modifiers, keysym, action, options)
end

bind("SUPER + Return", function() zl.exec_command("otter-term") end)
bind("SUPER + SHIFT + Q", function() zl.exec_command("otter-logout") end)
```

## Modifiers

| Constant | Meaning |
|---|---|
| `zl.MOD_SHIFT` | Shift |
| `zl.MOD_CTRL` | Ctrl |
| `zl.MOD_ALT` | Alt |
| `zl.MOD_LOGO` | Super (the "Windows" key) |

Combine with `+` or `bit.bor`.

## Changing and removing binds

There is no `zl.unbind`. Binds belong to the config run that made them. To change or remove a bind, edit your config and save it.

When you save `init.lua` or a `.lua` module beside it:
1. Zoolander reloads the whole config in a new Lua state.
2. Every `zl.bind` call makes a new bind.
3. If the run succeeds, Zoolander removes every bind from the previous run.
4. If the run fails, Zoolander removes the binds the failed run made and keeps the previous config.

## Examples

### Workspace keys

```lua
for i = 1, 9 do
    local name = tostring(i)
    zl.bind(zl.MOD_LOGO, name, function() zl.workspace(name) end, { description = "Workspace " .. name })
    zl.bind(zl.MOD_LOGO + zl.MOD_SHIFT, name, function() zl.move_window_workspace(name) end, { description = "Move to Workspace " .. name })
end
```

### Window management

```lua
local mod = zl.MOD_LOGO

zl.bind(mod, "q", function() zl.close_window() end)
zl.bind(mod, "f", function() zl.toggle_fullscreen() end)
zl.bind(mod, "s", function() zl.toggle_floating() end)
zl.bind(mod, "a", function() zl.toggle_pin() end)
zl.bind(mod, "z", function() zl.toggle_special_workspace("") end)
zl.bind(mod, zl.KEY_TAB, function() zl.toggle_overview() end)

for _, dir in ipairs({ "left", "right", "up", "down" }) do
    local key = ({ left = zl.KEY_LEFT, right = zl.KEY_RIGHT, up = zl.KEY_UP, down = zl.KEY_DOWN })[dir]
    zl.bind(mod, key, function() zl.focus_direction(dir) end)
    zl.bind(mod + zl.MOD_SHIFT, key, function() zl.move_window_direction(dir) end)
end
```

### Zoom a Canvas with the wheel

```lua
zl.bind_axis(zl.MOD_LOGO, zl.AXIS_UP, function() zl.layout("zoom", 1) end)
zl.bind_axis(zl.MOD_LOGO, zl.AXIS_DOWN, function() zl.layout("zoom", -1) end)
```

## Scroll directions

| Constant | Meaning |
|---|---|
| `zl.AXIS_LEFT` | Scroll left |
| `zl.AXIS_RIGHT` | Scroll right |
| `zl.AXIS_UP` | Scroll up |
| `zl.AXIS_DOWN` | Scroll down |

## Screen corners

| Constant | Meaning |
|---|---|
| `zl.CORNER_TOP_LEFT` | Top-left corner |
| `zl.CORNER_TOP_RIGHT` | Top-right corner |
| `zl.CORNER_BOTTOM_LEFT` | Bottom-left corner |
| `zl.CORNER_BOTTOM_RIGHT` | Bottom-right corner |
