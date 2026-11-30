# Configuring Zoolander

## Config location

Zoolander uses the first of these that applies:

| Order | Path | When |
|---|---|---|
| 1 | The path you pass with `--config=PATH` | Always, when given |
| 2 | `$XDG_CONFIG_HOME/zoolander/init.lua` | `XDG_CONFIG_HOME` is an absolute path |
| 3 | `$HOME/.config/zoolander/init.lua` | Otherwise |

The config file can be at most 1 MiB. When the default `init.lua` does not exist, Zoolander copies its starter config from `/usr/share/zoolander/config` into that directory and loads it. It never overwrites a file.

## Lua basics

Zoolander embeds LuaJIT, so the config uses Lua 5.1 syntax.

### Opened standard libraries

- base functions (`print`, `pairs`, `ipairs`, `tostring`, `assert`, `pcall` and so on)
- `table`, `string`, `math` and `bit`

### Removed functions

`dofile`, `loadfile`, `load`, `loadstring` are removed. `io`, `os`, `package`, `debug`, `jit`, `ffi` are not opened. This keeps config code away from files and native code by accident. It is not a sandbox: `zl.exec_command` runs `/bin/sh -c` on purpose.

### Settings vs actions

Settings are functions that take a table:

```lua
zl.set_keyboard({ layout = "gb", repeat_rate = 30, repeat_delay = 400 })
```

Bindings take a modifier mask, a key and a function:

```lua
zl.bind(zl.MOD_LOGO + zl.MOD_SHIFT, "q", function() return zl.close_window() end)
```

Combine modifiers with `+` or `bit.bor`. A key can be one of the `zl.KEY_*` constants, a numeric XKB keysym, or a one-character printable string.

### Top level versus startup

The first config pass runs before the compositor is attached. During that pass, actions such as `zl.workspace`, `zl.close_window` and `zl.exec_command` do nothing, return `false`, and log one warning:

```
zoolander: zl.exec_command does nothing before compositor startup; use a startup handler or binding
```

Put setters at the top level. Put actions with side effects in a binding or a startup handler:

```lua
zl.set_layout("dwindle", 0.6, 1)
zl.on("startup", function()
    zl.exec_command("otter-bar")
end)
```

### Reloads

A reload runs your config with the compositor attached. A dispatcher at the top level of the file runs on every reload that reaches it, even if a later line makes the reload fail. Keep side effects in binds and handlers.

## Splitting the config into modules

`require("name")` loads a module from the config directory. Zoolander uses its own loader, not Lua's `package` library:

- A name may contain letters, digits, `_`, `-` and dots.
- Dots map to subdirectories. `require("theme.colors")` loads `theme/colors.lua` or `theme/colors/init.lua`.
- Zoolander tries `name.lua` first, then `name/init.lua`.
- The resolved path must stay inside the config directory. Paths that escape it are rejected.
- Modules are text only, limited to 1 MiB, and cached for the life of the current config runtime.

A module can return a value:

```lua
-- ~/.config/zoolander/colors.lua
return { active = "#7aa2f7", inactive = "#414868" }

-- ~/.config/zoolander/init.lua
local colors = require("colors")
```

## How to change a setting

1. **Find the setting** — look it up in [Variables](04-variables.md).
2. **Add it to your config** — add the call at the top level of `init.lua` or in a module.
3. **Save the file** — Zoolander reloads as soon as the file is written.
4. **Check the result** — ask the control socket: `zoolanderctl status`. `config_ok=true` means success.

To change settings without editing Lua, use Zoolander Settings (`zoolander-settings`). It edits the same files in place and keeps your comments and code.

## Config lifecycle

### Load order

1. Zoolander creates a fresh Lua state and resets every setting to its default.
2. It runs `init.lua`. Setters record settings. Binds, event handlers and a custom layout function are registered with the new Lua state.
3. If the file fails to compile or raises an error, Zoolander throws the new state away and restores the settings it had before.
4. If it succeeds, the new state becomes the live one. Zoolander applies the new settings, removes the binds and layout function of the old state, then closes it.
5. `config_reloaded` fires on the new state.

### What survives a reload

| Kept | Replaced |
|---|---|
| Open windows, their workspaces and positions | All settings |
| Each workspace's current layout (unless reload changes global layout) | Binds, event handlers, custom layout function |
| Spatial layout state: camera, groups, shelves | Lua globals and module values |
| Processes started by `zl.exec_command` | Window addresses from `zl.get_windows` |
