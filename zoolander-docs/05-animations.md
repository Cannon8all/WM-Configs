# Animations

Zoolander splits its animations into nine leaves. Each leaf has its own on/off switch, duration, curve and style. A global switch sits above them all.

> **Note:** Animations are off by default. The global switch starts as `false`.

## Quick start

```lua
zl.set_animations_enabled(true)

local decel = { x1 = 0.1, y1 = 1, x2 = 0, y2 = 1 }
zl.set_animation_leaf("windows_in", { duration = 400, curve = decel, style = "slide" })
zl.set_animation_leaf("windows_out", { duration = 400, curve = decel, style = "slide" })
zl.set_animation_leaf("windows_move", { duration = 400, curve = decel })
zl.set_animation_leaf("fade", { duration = 400, curve = decel })
zl.set_animation_leaf("workspaces", { duration = 800, curve = decel })
zl.set_animation_leaf("layers", { duration = 800, curve = decel, style = "slide" })
```

## Leaves

| Leaf | What it animates | Uses `style` |
|---|---|---|
| `windows_in` | A window opening: its first placement on screen. | yes |
| `windows_out` | A window closing. | yes |
| `windows_move` | A window changing position or size: retiling, moving, resizing. | no |
| `fade` | Opacity fade-in/out when a window opens/closes. | no |
| `layers` | Layer shell surfaces (bars, docks, notifications, launchers). | yes |
| `workspaces` | Switching workspaces, and opening/closing the overview. | yes |
| `camera` | Camera pans and reveals in spatial layouts. | no |
| `layout` | Selection changes in spatial layouts. | no |
| `windows_minimize` | A window minimizing and coming back. | yes |

`zl.set_reduced_motion(true)` skips the `camera` and `layout` leaves and turns `windows_minimize` into a plain fade.

## Default values

| Leaf | Enabled | Duration | Curve | Style | Percent |
|---|---|---|---|---|---|
| global switch | `false` | — | — | — | — |
| `windows_in` | `false` | 180 ms | `ease_out_cubic` | `slide` | 20 |
| `windows_out` | `false` | 180 ms | `ease_out_cubic` | `slide` | 20 |
| `windows_move` | `true` | 180 ms | `ease_out_cubic` | `slide` | 20 |
| `fade` | `false` | 180 ms | `ease_out_cubic` | `slide` | 20 |
| `layers` | `false` | 180 ms | `ease_out_cubic` | `slide` | 20 |
| `workspaces` | `true` | 180 ms | `ease_out_cubic` | `slide` | 20 |
| `camera` | `true` | 170 ms | `ease_out_cubic` | `slide` | 20 |
| `layout` | `true` | 180 ms | `ease_out_cubic` | `slide` | 20 |
| `windows_minimize` | `true` | 250 ms | `ease_out_cubic` | `minimize` | 20 |

A leaf only runs when both the global switch and the leaf are on.

## Layer animation rules

```lua
zl.add_layer_animation_rule("^(otter-notifications)$", "slide right")
```

| Name | Description | Type |
|---|---|---|
| `namespace` | The namespace the client gave the surface. | string |
| `output`, `layer` | Output name and layer. | string |
| `pid` | Process ID, or `null`. | int |
| `x`, `y`, `width`, `height` | Position and size in global layout coordinates. | int |
| `anchor` | `{ top, bottom, left, right }` booleans. | table |
| `exclusive_zone` | The exclusive zone the surface asked for. | int |
| `margin` | `{ top, right, bottom, left }` in logical pixels. | table |
| `keyboard_interactivity` | `none`, `exclusive` or `on_demand`. | enum |
| `mapped` | Whether the surface is mapped. | bool |
