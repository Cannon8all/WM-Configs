# Hooks and Events

Run Lua when Zoolander starts, reloads its config, or gains and loses an output.

## Register an event handler

```lua
zl.on(event, callback)
```

| Name | Description | Type |
|---|---|---|
| `event` | One of the event names below. | string |
| `callback` | The function to call. | function |

## Events

| Event | Fires when | Callback arguments |
|---|---|---|
| `startup` | Once per compositor run, after the first config load, after the backend and Xwayland have started, and before any `--spawn` command runs. | none |
| `config_reloaded` | After every successful config load, including the first one. Does not fire when a reload fails. | none |
| `output_added` | When an output is connected, or when an output that was turned off is turned on again. | monitor table |
| `output_removed` | When an output is disconnected or turned off, after its windows have moved. | monitor table |

### Monitor table

See [Monitors](08-monitors.md) for `zl.monitor_info` and output rules.

## Modules

- Module names may contain letters, digits, `_`, `-` and single dots between parts.
- The resolved file must stay inside the config directory. Symbolic links that point outside it are refused.
- A module runs once per config load and its return value is cached. A reload starts with an empty cache.
- The module receives its name as its first argument.

```lua
-- init.lua
local layouts = require("layouts")
layouts.setup({ announce = function(name) zl.exec_command("notify-send " .. name) end })
require("keybinds")
require("windows")
```

## Query windows

```lua
zl.get_windows() -> { window, ... }
zl.window_count() -> integer
```

`zl.get_windows()` returns an array with one table per window Zoolander manages, on every output. Before the compositor starts, the array is empty.

### Window table fields

| Field | Description | Type |
|---|---|---|
| `address` | Opaque handle. Pass to `zl.move_window_workspace`. | light userdata |
| `app_id` | App ID (X11: `WM_CLASS` class). | string |
| `title` | Window title. | string |
| `tag` | xdg-toplevel-tag tag, empty when unset. | string |
| `workspace` | `{ name, special }` table. | table |
| `mapped` | `true` when the window is mapped. | bool |
| `floating` | `true` when the window floats. | bool |
| `fullscreen` | `true` when the window is fullscreen. | bool |
| `pinned` | `true` when the window is pinned. | bool |
| `gtk_modal` | `true` when GTK marks the window modal. | bool |
| `appmenu_service`, `appmenu_path` | KDE app menu D-Bus service and object path. | string |
| `gtk_application_id` | GTK application ID. | string |
| `gtk_app_menu_path`, `gtk_menubar_path` | GTK menu object paths. | string |

### Window addresses

`zoolanderctl eval` runs Lua in the live config, so it can call global functions the config defines.

## Example: Per-monitor workspaces on hotplug

```lua
local monitors = {
    { output = "DP-1", workspace = "1" },
    { output = "DP-2", workspace = "2" },
}

local function place(monitor)
    for _, m in ipairs(monitors) do
        if m.output == monitor.name then
            zl.workspace_on_monitor(m.output, m.workspace)
            zl.set_workspace_persistent(m.workspace, true, m.output)
        end
    end
end

zl.on("startup", function()
    for i = 0, zl.monitor_count() - 1 do place(zl.monitor_info(i)) end
end)
zl.on("output_added", place)
zl.on("config_reloaded", function()
    for i = 0, zl.monitor_count() - 1 do place(zl.monitor_info(i)) end
end)
```
