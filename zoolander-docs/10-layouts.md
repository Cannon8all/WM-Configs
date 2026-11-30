# Layouts

Zoolander arranges each workspace with one layout. You set a global layout with `zl.set_layout`, give single workspaces their own with `zl.set_workspace_layout`, and switch the focused workspace at runtime with `zl.layout`.

## Two families

- **Classic tilers:** dwindle, master_stack, grid, monocle, spiral, scrolling and floating.
- **Spatial layouts:** canvas, lanes, accordion, workbench and pairs.

Windows keep their real size and the layout moves a camera or groups them. The layout switcher adds three entries built on these: Side Shelves, Islands and Anchors.

## Set the global layout

```lua
zl.set_layout(name [, ratio [, master_count [, axis]]])
```

| Name | Description | Type | Default |
|---|---|---|---|
| `name` | Layout name. `master` is an alias for `master_stack`. | string | `master_stack` |
| `ratio` | A fraction in `(0, 1]`, or a whole number `2..999` read as thousandths. | number | `0.6` |
| `master_count` | Number of master windows, `1..65535`. | int | `1` |
| `axis` | `auto`, `horizontal`, `vertical` or `perpendicular`. | string | `auto` |

```lua
zl.set_layout("dwindle")
zl.set_layout("master", 0.55, 2)          -- two masters, 55% wide
zl.set_layout("scrolling", 0.5, 1, "vertical")
```

Invalid arguments raise a Lua error.

### Perpendicular axis

`perpendicular` runs the layout across the direction workspaces slide in, which the workspaces animation style sets. With the default sideways slide, a perpendicular Scrolling strip runs up and down.

## Layout switcher

The switcher steps the focused workspace through 15 entries:

| # | Entry | Layout underneath | What you get |
|---|---|---|---|
| 1 | `canvas` | `canvas` | A two-dimensional desk. Windows keep their size. |
| 2 | `shelves` | `floating` | Floating windows in the middle and live app shelves on both edges. |
| 3 | `islands` | `canvas` | Canvas with named groups drawn as outlined islands. |
| 4 | `lanes` | `lanes` | Named rows that scroll sideways. |
| 5 | `accordion` | `accordion` | One window expanded, the others as live previews in side trays. |
| 6 | `workbench` | `workbench` | A primary window with tools attached as tabs. |
| 7 | `pairs` | `pairs` | Two panes side by side or stacked. |
| 8 | `anchors` | `canvas` | Canvas with the focused window pinned to the screen. |

```lua
zl.bind(zl.MOD_LOGO, string.byte("l"), function() return zl.layout("layout_cycle", 1) end)
zl.bind(zl.MOD_LOGO + zl.MOD_SHIFT, string.byte("l"), function() return zl.layout("layout_cycle", -1) end)
```

## Dwindle

```lua
zl.set_dwindle({
    preserve_split = false,
    smart_split = false,
    smart_resizing = true,
    force_split = 0,
    split_width_multiplier = 1.0,
})
```

### Flip a split

```lua
zl.bind(zl.MOD_LOGO, string.byte("j"), function() return zl.toggle_split() end)
```

## Scrolling

### Column actions

| Function | Arguments | Description |
|---|---|---|
| `zl.cycle_column_width([step])` | `"next"` or `"previous"` | Step the focused column's width to the next preset. |
| `zl.move_column(direction)` | `"left"`, `"right"`, `"up"`, `"down"` | Swap the focused column with its neighbour. |
| `zl.move_column_to_monitor(output)` | direction or name | Move the focused column to the output. |

### Column width presets

```lua
zl.set_scrolling({ width_presets = "33.3%, 66.7%, 100%" })
```

Accepts percentages, fractions, or plain numbers, separated by commas, semicolons or spaces.

## Tab groups

| Action | Arguments | Effect |
|---|---|---|
| `group_join` | `a`: direction | Put the focused window in the tab group of its neighbour. |
| `group_remove` | — | Take the focused window out of its group. |
| `tab`, `group_cycle` | `a`: `1` / `-1` | Step to the next or previous tab/group. |

```lua
local L, A = zl.MOD_LOGO, zl.MOD_ALT
for _, dir in ipairs({ "left", "right", "up", "down" }) do
    local key = ({ left = zl.KEY_LEFT, right = zl.KEY_RIGHT, up = zl.KEY_UP, down = zl.KEY_DOWN })[dir]
    zl.bind(L + A, key, function() return zl.layout("group_join", dir) end)
end
zl.bind(L + A, string.byte("x"), function() return zl.layout("group_remove") end)
```

## Spatial layouts — Reduced motion

```lua
zl.set_reduced_motion(true)
```

Skips the `camera` and `layout` animation leaves and turns `windows_minimize` into a plain fade.

## Run layout actions

```lua
zl.layout(action [, a [, b]]) -> "done" | "no_target" | "unavailable"
```

### Actions

| Action | Arguments | Effect |
|---|---|---|
| `focus` | `a`: direction | Focus a neighbour. |
| `move` | `a`: direction, `b`: step in px | Move or reorder. |
| `resize` | `a`: direction, `b`: step in px | Resize the window or divider. |
| `cycle` | `a`: `1` / `-1` | Next or previous unit. |
| `primary` | — | The layout's primary action. |
| `region` | `a`: `1` / `-1` | Cycle focus regions. |
| `inspect` | — | Show the focused window at a readable size. |
| `pan` | `a`, `b`: pixels | Pan the camera, animated. |
| `pan_direct` | `a`, `b`: pixels | Pan the camera, without animation. |
| `zoom` | `a`: notches | Zoom a Canvas in (positive) or out (negative). |
| `undo` | — | Undo the last layout change. |
| `preset` | `a`: `1..8` | Switch to a preset. |
| `group_cycle` | `a`: `1` / `-1` | Next or previous group. |
| `group_rename` | text: new name | Rename the active group. |
| `park` | `a`: `"left"` / `"right"` | Park a window to a side. |
| `commands` | — | Open the commands palette. |

## Read the layout state

### `zl.layout_context()`

```lua
zl.bind(zl.MOD_LOGO + zl.MOD_SHIFT, zl.KEY_LEFT, function()
    local context = zl.layout_context()
    if context and context.spatial then return zl.layout("move", "left") end
    return zl.move_window_workspace("1")
end)
```

### `zl.layout_info()`

Returns a JSON string with: `layout`, `layout_name`, `workspace`, `output`, `area`, `camera`, `lanes_y`, `shelves`, `inspect`, `groups`, `active`, `focus`, `hint`, `windows`, `truncated`.

```sh
zoolanderctl eval 'return zl.layout_info()'
```

## Custom Lua layouts

Pass a function to `zl.set_layout` instead of a name:

```lua
zl.set_layout(function(index, count, width, height)
    return x, y, w, h
end)
```

| Argument | Description |
|---|---|
| `index` | Zero-based position of the window among tiled windows. |
| `count` | Number of tiled windows. |
| `width`, `height` | Size of the workspace's main area in pixels. |

```lua
zl.set_layout(function(index, count, width, height)
    local w = math.floor(width * 0.6)
    local h = math.floor(height / count)
    return math.floor((width - w) / 2), index * h, w, h
end)
```

> **Note:** If the function raises an error, Zoolander logs it and uses the built-in placement. The function only runs for classic tilers. Spatial layouts and `floating` ignore it.

## Layout names

| Name | Description | Uses axis |
|---|---|---|
| `dwindle` | Automatic tiling. | No |
| `master_stack` (alias `master`) | Master column on left, stack on right. | No |
| `grid` | Grid layout. | No |
| `monocle` | One window fullscreen. | No |
| `spiral` | Spiral layout. | No |
| `scrolling` | Vertical or horizontal strip. | Yes |
| `floating` | All windows float. | No |
| `canvas` | 2D desk with camera. | No |
| `shelves` | Floating + app shelves. | No |
| `islands` | Canvas with islands. | No |
| `lanes` | Named rows that scroll sideways. | Yes |
| `accordion` | One expanded, others in trays. | Yes |
| `workbench` | Primary window with tab tools. | Yes |
| `pairs` | Two panes side by side/stacked. | No |
| `anchors` | Canvas with pinned focused window. | No |
