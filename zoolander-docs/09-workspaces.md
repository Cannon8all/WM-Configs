# Workspaces

## Workspace names

- A name is any string from 1 to 127 bytes. `"1"`, `"web"` and `"chat 2"` are all valid.
- Names are **per monitor**. Each new monitor starts with a workspace called `1`, so two monitors can each have a `1`.
- `special` and names starting with `special:` are reserved for special workspaces.
- Zoolander creates a workspace the first time you switch to it or move a window to it.
- Zoolander does not delete a workspace when it becomes empty.

## Workspace functions

### `zl.workspace_info(name) -> table | nil`

Returns `nil` when no workspace has that name, or before startup. Otherwise returns the first workspace with that name:

| Field | Description |
|---|---|
| `name` | Workspace name |
| `special` | `true` for special workspaces |
| `empty` | `true` if the workspace has no windows |

For a special workspace, pass the full name, such as `"special"` or `"special:term"`.

### `zl.set_workspace_persistent(name, persistent [, monitor]) -> boolean`

Marks a workspace as persistent (kept while empty).

### `zl.set_workspace_layout(workspace, name [, ratio [, master_count [, axis]]])`

Calling it again for the same name replaces that workspace's rule. You can have up to 32 rules.

```lua
zl.set_layout("dwindle", 0.6, 1)
zl.set_workspace_layout("3", "scrolling", 0.6, 1)
```

### `zl.set_workspace_gesture(enabled [, fingers])`

Turn workspace swipe gestures on or off and set the finger count (`2..10`).

## Special workspaces

Dim the windows behind an open special workspace with the `special` strength in `zl.set_dim`.

### `zl.toggle_special_workspace(name) -> boolean`

Show or hide a special workspace. Names starting with `special:` are created hidden.

## Split workspaces recipe

Zoolander has no built-in per-monitor workspace sets. A `split_workspaces.lua` module from a working config gives each monitor its own numbered set.

```lua
-- init.lua
local split = require("split_workspaces")
split.setup({
    workspace_count = 5,
    monitor_priority = { "DP-3", "DP-2" },
    enable_wrapping = false,
})
```

```lua
-- keybinds.lua
local split = require("split_workspaces")

for i = 1, split.get_amount_of_workspaces() do
    local key = tostring(i)
    zl.bind(zl.MOD_LOGO, key, split.workspace(key))
    zl.bind(zl.MOD_LOGO + zl.MOD_SHIFT, key, split.move_to_workspace_silent(key))
end
zl.bind(zl.MOD_LOGO + zl.MOD_CTRL, zl.KEY_LEFT, split.cycle_workspaces("prev"))
zl.bind(zl.MOD_LOGO + zl.MOD_CTRL, zl.KEY_RIGHT, split.cycle_workspaces("next"))
zl.bind_axis(zl.MOD_LOGO, zl.AXIS_DOWN, split.cycle_workspaces("next"))
zl.bind_axis(zl.MOD_LOGO, zl.AXIS_UP, split.cycle_workspaces("prev"))
```

### Setup options

| Name | Description | Type | Default |
|---|---|---|---|
| `workspace_count` | Workspaces per monitor. | positive int | **required** |
| `monitor_priority` | Monitor names in slot order. | list of strings | `{}` |
| `enable_wrapping` | Wrap from last to first workspace when cycling. | bool | `false` |
| `keep_focused` | After a remap, keep the workspace each monitor showed. | bool | `true` |
| `enable_persistent_workspaces` | Mark every mapped workspace persistent. | bool | `true` |

### Module functions

| Function | Arguments | Description |
|---|---|---|
| `setup` | `options` | Stores options and registers handlers. |
| `workspace` | `index` | Switches to `index` in the active monitor's set. |
| `move_to_workspace` | `index` | Moves the focused window to `index` and follows. |
| `move_to_workspace_silent` | `index` | Same, without following. |
| `cycle_workspaces` | `"next"` or `"prev"` | Steps through the active monitor's set. |
| `get_amount_of_workspaces` | — | Returns `workspace_count`. |
| `grab_rogue_windows` | — | Moves every mapped window outside all sets to the active monitor's workspace. |
