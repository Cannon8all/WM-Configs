# Dispatchers

Dispatchers are the `zl` functions that act on the running compositor. You usually call them from a bind callback:

```lua
zl.bind(zl.MOD_LOGO, "q", function() zl.close_window() end)
```

## Where you can call them

Dispatchers do nothing during the first config load (before the compositor starts). They return `false` and print one warning:

```
zoolander: zl.exec_command does nothing before compositor startup; use a startup handler or binding
```

Call them from a bind, or from a `startup` handler to run something once at login:

```lua
zl.on("startup", function()
    zl.exec_command("otter-bar")
end)
```

> **Warning:** A reload runs your config with the compositor attached. A dispatcher at the top level runs on every reload that reaches it. Keep side effects in binds and handlers.

## Reference

| Function | Arguments | Description |
|---|---|---|
| `zl.exec_command(command) -> boolean` | `command` | Run a shell command with `/bin/sh -c`. |
| `zl.quit()` | — | Shut down the compositor. |
| `zl.close_window() -> boolean` | — | Ask the focused window to close. |
| `zl.toggle_floating() -> boolean` | — | Float or tile the focused window. |
| `zl.toggle_fullscreen() -> boolean` | — | Fullscreen or restore the focused window. |
| `zl.toggle_pin() -> boolean` | — | Pin the focused window to all workspaces of its monitor. |
| `zl.toggle_overview() -> boolean` | — | Open or close the workspace overview. |
| `zl.toggle_split() -> boolean` | — | Flip the Dwindle split holding the focused window. |
| `zl.focus_direction(direction) -> boolean` | `"left"`, `"right"`, `"up"`, `"down"` | Move focus to the neighbouring window. |
| `zl.move_window_direction(direction) -> boolean` | `"left"`, `"right"`, `"up"`, `"down"` | Move the focused window in a direction or to the next monitor. |
| `zl.focus_monitor(direction) -> boolean` | `"left"`, `"right"`, `"up"`, `"down"` | Move focus and pointer to the neighbouring monitor. |
| `zl.move_column(direction) -> boolean` | `"left"`, `"right"`, `"up"`, `"down"` | Swap the focused Scrolling column with its neighbour. |
| `zl.move_column_to_monitor(output) -> boolean` | direction or name | Move the focused column to the output in a direction. |
| `zl.cycle_column_width([step]) -> boolean` | `"next"` or `"previous"` | Step the focused column's width to the next preset. |
| `zl.move_floating(dx, dy) -> boolean` | pixel offsets | Move the focused floating window. |
| `zl.resize_floating(dw, dh) -> boolean` | pixel offsets | Resize the focused floating window. |
| `zl.resize_window(dw, dh) -> boolean` | pixel offsets | Resize the focused window (floating or tiled). |
| `zl.begin_move() -> boolean` | — | Start interactive pointer move of the focused window. |
| `zl.begin_resize() -> boolean` | — | Start interactive pointer resize of the focused window. |
| `zl.workspace(name) -> boolean` | workspace name | Switch to a workspace. |
| `zl.toggle_special_workspace(name) -> boolean` | special name | Show or hide a special workspace. |
| `zl.move_window_workspace(name [, follow [, address]]) -> boolean` | target name, follow, address | Move the focused window to a workspace. |
| `zl.workspace_on_monitor(monitor, workspace) -> boolean` | output name, workspace | Show a workspace on a named monitor. |

## Workspace details

### `zl.workspace(name)`

Switches the active monitor to the workspace called `name`. If the name is free, Zoolander creates the workspace. If another monitor already has it, Zoolander switches that monitor to it. A name starting with `special` toggles a special workspace.

### `zl.move_window_workspace(name [, follow [, address]])`

| Name | Description | Default |
|---|---|---|
| `name` | Target workspace name (1–127 bytes). Special workspace names are refused. | required |
| `follow` | Switch to the target workspace after the move. | `false` |
| `address` | A window's `address` from `zl.get_windows()`. | focused window |

### `zl.workspace_on_monitor(monitor, workspace)`

Shows `workspace` on the monitor named `monitor`, such as `"DP-1"`.

## Queries for callbacks

| Function | Arguments | Description |
|---|---|---|
| `zl.window_count()` | — | Number of windows. Returns `0` before startup. |
| `zl.get_windows()` | — | One table per window. See below. |
| `zl.monitor_count()` | — | Number of connected monitors. |
| `zl.monitor_info(index)` | zero-based index | Monitor table for the monitor at `index`. |
| `zl.active_monitor_index()` | — | Zero-based index of the active monitor. |
| `zl.monitor_at_cursor_index()` | — | Zero-based index of the monitor under the pointer. |
| `zl.workspace_info(name)` | workspace name | `{ name, special, empty }` for a workspace. |
| `zl.layout_context()` | — | The focused workspace's layout, switcher entry, placement and flags. |
| `zl.layout_info()` | — | JSON snapshot of the focused workspace's layout state. |
| `zl.bindings()` | — | List the binds of the running config. |
| `zl.global_shortcuts()` | — | List the global shortcuts applications have registered. |

### Window table fields (from `zl.get_windows()`)

| Field | Description | Type |
|---|---|---|
| `address` | Opaque handle for this window. | light userdata |
| `app_id` | App ID (X11: `WM_CLASS` class). | string |
| `title` | Window title. | string |
| `tag` | xdg-toplevel-tag tag. | string |
| `workspace` | `{ name, special }` table. | table |
| `mapped` | `true` when the window is mapped. | bool |
| `floating` | `true` when the window floats. | bool |
| `fullscreen` | `true` when the window is fullscreen. | bool |
| `pinned` | `true` when the window is pinned. | bool |
| `gtk_modal` | `true` when GTK marks the window modal. | bool |
| `gtk_application_id` | GTK application ID. | string |
| `gtk_app_menu_path` | GTK menu object path. | string |
| `gtk_menubar_path` | GTK menubar object path. | string |
