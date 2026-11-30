# Monitors

Zoolander calls a connected display an **output**, or a **monitor** in the Lua API. You configure outputs with `zl.output_rule` and read their state with the monitor query functions.

## Output names

```bash
zoolanderctl eval "local o={} for i=0,zl.monitor_count()-1 do o[+1]=zl.monitor_info(i).name end return table.concat(o,' ')"
```

## `zl.output_rule(options)`

Adds a rule for one output. You can have up to 16 rules, one per output name.

Only `output` is required. A field you leave out keeps what the output has now.

| Name | Description | Type | Default |
|---|---|---|---|
| `output` | Output name, 1–127 bytes. | string | **required** |
| `width` | Mode width in pixels, 1–16384. | int | current mode |
| `height` | Mode height in pixels, 1–16384. | int | current mode |
| `refresh` | Refresh rate in Hz. Fractions allowed. | number | current mode |
| `x` | Horizontal position in global layout, in logical pixels. | number | current position |
| `y` | Vertical position in global layout, in logical pixels. | number | current position |
| `scale` | Scale factor, 0.01–8. Fractional values work. | number | current scale |
| `transform` | Rotation and flip. | enum | current transform |
| `enabled` | `false` turns the output off. | bool | `true` |
| `primary` | Makes this the primary output. | bool | `false` |

### Transforms

| Value | Description |
|---|---|
| `normal` | No rotation or flip. |
| `90` | Rotate 90° clockwise. |
| `180` | Rotate 180°. |
| `270` | Rotate 270° clockwise. |
| `flipped` | Flip horizontally. |
| `flipped-90` | Flip and rotate 90°. |
| `flipped-180` | Flip and rotate 180°. |
| `flipped-270` | Flip and rotate 270°. |

### Example

```lua
zl.output_rule({ output = "DP-3", width = 3840, height = 2160, refresh = 240, x = 0, y = 0, scale = 2 })
zl.output_rule({ output = "DP-2", width = 2560, height = 1440, refresh = 240, x = 1920, y = 0, scale = 1 })
```

## Presentation per output

These fields override the global `zl.set_presentation` value for this output.

| Name | Description | Type |
|---|---|---|
| `vrr` | `"off"`, `"always"`, `"fullscreen"`, `"fullscreen_game"` |
| `hdr` | `"off"`, `"auto"`, `"always"` |
| `bitdepth` | `8`, `10`, `12` |
| `sdr_eotf` | `"srgb"`, `"bt709"`, `1.8`, `2.2`, `2.4` |
| `sdr_white` | SDR white point in nits |
| `sdr_black` | SDR black point in nits |
| `sdr_saturation` | SDR saturation boost |
| `max_luminance` | Max luminance in nits |
| `min_luminance` | Min luminance in nits |
| `max_avg_luminance` | Max average luminance in nits |
| `color_profile` | `"srgb"` or `"edid"` |

```lua
zl.output_rule({ output = "DP-1", hdr = "always", vrr = "fullscreen_game", max_luminance = 600 })
```

> **Note:** Use `color_profile = "edid"` only with the display in its native or wide colour mode. In its own sRGB picture mode the display already maps sRGB, and colours come out desaturated.

## Change presentation at runtime

```lua
zl.set_presentation({ hdr = "always" }, "DP-1")
```

A value set this way lasts until the config reloads. Zoolander keeps the value by connector name.

```lua
-- Check what a monitor runs with:
zl.presentation("DP-1")

-- Toggle HDR on the focused monitor:
zl.toggle_hdr()
zl.toggle_hdr("DP-1")
```

## Direct scanout

`zoolanderctl monitors` shows a `direct scanout:` line per output with `active` or the reason the last frame was composited, and whether the plane has a colour pipeline.

## Hotplug

```lua
zl.on("output_added", function(monitor)
    zl.workspace_on_monitor(monitor.name, "1")
end)

zl.on("output_removed", function(monitor)
    zl.exec_command("notify-send 'Disconnected " .. monitor.name .. "'")
end)
```

## Monitor queries

| Function | Arguments | Description |
|---|---|---|
| `zl.monitor_count()` | — | Number of connected monitors. Returns `0` before startup. |
| `zl.monitor_info(index)` | zero-based index | Monitor table, or `nil`. |
| `zl.active_monitor_index()` | — | Zero-based index of the active monitor, or negative when there is none. |
| `zl.monitor_at_cursor_index()` | — | Zero-based index of the monitor under the pointer, or negative. |
| `zl.focus_monitor(direction)` | `"left"`, `"right"`, `"up"`, `"down"` | Moves focus and pointer to the nearest monitor in that direction. |

### Monitor table fields

`zl.monitor_info` returns a table with these fields. The `output_added` and `output_removed` handlers get the same table.

| Field | Description |
|---|---|
| `id` | Output ID |
| `name` | Connector name (e.g. `"DP-1"`) |
| `mirror` | Whether this output mirrors another |
| `active_workspace` | `{ name }` table with the active workspace name |
| `width`, `height` | Mode dimensions in pixels |
| `refresh` | Refresh rate in Hz |
| `scale` | Scale factor |
| `transform` | Current transform |
| `x`, `y` | Position in the global layout |
| `make`, `model`, `serial` | Hardware info |
| `active` | Whether the output is enabled |

## Examples

### Bind keys to monitors

`zl.move_window_direction` moves a window to the next monitor once it reaches the edge of the layout.

```lua
for _, dir in ipairs({ "left", "right", "up", "down" }) do
    local key = ({ left = zl.KEY_LEFT, right = zl.KEY_RIGHT, up = zl.KEY_UP, down = zl.KEY_DOWN })[dir]
    zl.bind(zl.MOD_LOGO + zl.MOD_SHIFT, key, function() zl.move_window_direction(dir) end)
end
```
