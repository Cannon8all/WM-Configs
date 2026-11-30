# Variables

Every global Zoolander setting. Each setter owns one group of options.

## How setters apply

- A table setter starts from the current values and changes only the keys you pass. Two calls to the same setter in one file merge.
- Each config load first resets every setting to its built-in default.
- A key the setter does not know prints a warning. The rest of the call still applies.
- A value of the wrong type or outside its range raises a Lua error.

```lua
-- Both calls apply: size stays 4 after the second call.
zl.set_blur({ size = 4 })
zl.set_blur({ passes = 2 })
```

## Types

| Type | Description |
|---|---|
| `bool` | Lua `true` or `false`. Numbers and strings are rejected. |
| `int` | A Lua number. Zoolander checks the range first, then rounds to nearest whole number. |
| `float` | A Lua number. NaN and infinity are rejected. |
| `color` | A string: `"#RGB"`, `"#RGBA"`, `"#RRGGBB"` or `"#RRGGBBAA"`. Alpha comes last. |
| `enum` | A string from a fixed list. |
| `string` | A Lua string. Length limits listed per option. |

## Keyboard — `zl.set_keyboard(table)`

| Name | Description | Type | Default |
|---|---|---|---|
| `repeat_rate` | Repeated key presses per second. `0` turns it off. | int `0..1000` | `25` |
| `repeat_delay` | Milliseconds before repeat starts. | int `0..5000` | `600` |
| `numlock` | Turns Num Lock on or off when the config applies. | bool | `false` |
| `rules` | XKB rules name. | string ≤127 | unset |
| `model` | XKB keyboard model, e.g. `"pc105"`. | string ≤127 | unset |
| `layout` | XKB layout, or comma-separated list. | string ≤127 | unset |
| `variant` | XKB variant, e.g. `"dvorak"`. | string ≤127 | unset |
| `options` | XKB options, e.g. `"caps:escape"`. | string ≤127 | unset |

## Pointer — `zl.set_pointer(table)`

| Name | Description | Type | Default |
|---|---|---|---|
| `left_handed` | Swap left and right buttons. | bool | `false` |
| `accel_profile` | Acceleration profile. | enum: `flat`, `adaptive`, `default` | `default` |
| `sensitivity` | Pointer speed. Range `-12..12`. | float | `0` |
| `follow_mouse` | `"click"`, `"focus"`, or `2` (disabled). | enum | `"click"` |
| `rules_follow_pointer` | Window rules follow the pointer when moving to a workspace. | bool | `false` |

## Floating windows — `zl.set_floating(table)`

| Name | Description | Type | Default |
|---|---|---|---|
| `raise_on_hover` | Raise floating windows the pointer rests on. | bool | `false` |
| `raise_delay` | Delay before raising, in ms. | int | `0` |

## Presentation — `zl.set_presentation(table [, output])`

| Name | Description | Type | Default |
|---|---|---|---|
| `allow_tearing` | Allow tearing for fullscreen games. | bool | `false` |
| `immediate_fullscreen` | Make fullscreen windows appear immediately. | bool | `false` |
| `direct_scanout` | Direct scanout for fullscreen windows. | bool | `true` |
| `partial_damage` | Partial damage for fullscreen windows. | bool | `false` |
| `vrr` | Variable refresh rate. | enum: `"off"`, `"always"`, `"fullscreen"`, `"fullscreen_game"` | `"off"` |
| `hdr` | HDR mode. | enum: `"off"`, `"auto"`, `"always"` | `"auto"` |
| `sdr_eotf` | SDR transfer function. | enum: `"srgb"`, `"bt709"`, `1.8`, `2.2`, `2.4` | `"srgb"` |
| `sdr_white` | SDR white point in nits. | float | `80` |
| `sdr_black` | SDR black point in nits. | float | `0` |
| `sdr_saturation` | SDR saturation boost. | float | `1.0` |

## Xwayland — `zl.set_xwayland(table)`

| Name | Description | Type | Default |
|---|---|---|---|
| `enabled` | Turn Xwayland on or off. | bool | `true` |
| `force_zero_scaling` | Force zero scaling for X11 windows. | bool | `false` |

## Overview — `zl.set_overview(table)`

| Name | Description | Type | Default |
|---|---|---|---|
| `axis` | `"vertical"` or `"horizontal"`. | enum | `"horizontal"` |
| `rail` | `"bottom"` or `"top"`. | enum | `"bottom"` |
| `scale` | Card scale factor. | float | `0.8` |

## Window style — `zl.set_window_style(table)`

| Name | Description | Type | Default |
|---|---|---|---|
| `gaps_in` | Inner gaps (between windows). | int | `0` |
| `gaps_out` | Outer gaps (around the workspace). | int | `0` |
| `border_size` | Border width. | int `0..64` | `0` |
| `active_border` | Border colour of focused window. | color | `#7aa2f7` |
| `inactive_border` | Border colour of unfocused windows. | color | `#414868` |
| `rounding` | Corner rounding. | int `0..128` | `0` |
| `opacity` | Default window opacity. | float | `1.0` |
| `shadow` | Draw shadows. | bool | `true` |

## Server-side decorations — `zl.set_ssd(enabled_or_options)`

| Name | Description | Type | Default |
|---|---|---|---|
| `enabled` | Draw title bars. | bool | `false` |
| `floating_workspaces_only` | Only decorate windows on floating workspaces. | bool | `true` |
| `include_floating_windows` | Also decorate floating windows on tiled workspaces. | bool | `true` |
| `follow_theme` | Take styling from the Otter theme. | bool | `true` |
| `inactive_titlebar` | Title bar colour of unfocused windows. | color | `#1a1a21` |
| `show_title` | Draw the window title. | bool | `true` |
| `title_font` | Font for titles. | string ≤127 | `""` (sans-serif) |
| `title_font_size` | Title font size. | int `1..128` | `13` |
| `title_color` | Title text colour of focused window. | color | `#ebf0fa` |
| `inactive_title_color` | Title text colour of unfocused windows. | color | follows `title_color` |
| `title_align` | Title position. | enum: `left`, `center`, `right` | `"center"` |
| `buttons` | List of title bar buttons (up to 8). | table | no buttons |

Each button has: `action` (required, enum: `close`, `minimize`, `maximize`, `fullscreen`), `side` (`left`/`right`), `width` (`1..128`), `color`.

## Blur — `zl.set_blur(table)`

| Name | Description | Type | Default |
|---|---|---|---|
| `enabled` | Blur behind translucent windows. | bool | `true` |
| `size` | Blur radius per pass. | int `1..40` | `8` |
| `passes` | Number of blur passes. | int `1..8` | `1` |
| `ignore_opacity` | Draw blur at full strength regardless of surface opacity. | bool | `true` |
| `popups` | Also blur behind popups. | bool | `false` |
| `popups_ignorealpha` | Popup alpha threshold for blur. | float `0..1` | `0.2` |
| `input_methods` | Also blur behind input method popups. | bool | `false` |
| `input_methods_ignorealpha` | Input method alpha threshold. | float `0..1` | `0.2` |
| `noise` | Amount of noise added to blur. | float `0..1` | `0.0117` |
| `contrast` | Contrast of blurred backdrop. | float `0..2` | `0.8916` |
| `brightness` | Brightness of blurred backdrop. | float `0..2` | `1` |
| `vibrancy` | Saturation boost. | float `0..1` | `0.1696` |
| `vibrancy_darkness` | Holds vibrancy back on dark colours. | float `0..1` | `0` |

## Dimming — `zl.set_dim(table)`

| Name | Description | Type | Default |
|---|---|---|---|
| `inactive` | Dim unfocused windows. | float | `0` |
| `strength` | Dim strength for special workspaces and `dim_around` rules. | float | `0.3` |

## Tab bar — `zl.set_tab_bar(enabled_or_options)`

Tab bar over tab groups in tiled layouts. Off by default.

## Bell sound — `zl.set_bell_sound(name) -> boolean`

Pick the system bell sound, or silence it.

## Render GPU

Zoolander creates its renderer before loading your config. The setting saves to `$XDG_STATE_HOME/zoolander/render-gpu` and reads at the next start. Log out and back in after changing it.

## Output size — `zl.set_output_size(width, height) -> boolean`

Change the size of the primary output when the backend allows it.

## Settings read from outside Lua

| Source | What it sets | Default |
|---|---|---|
| `XCURSOR_THEME` | Cursor theme name. | unset |
| `XCURSOR_SIZE` | Cursor size in pixels. | `24` |
| `XCURSOR_PATH` | Extra cursor theme search path. | unset |
| `XKB_DEFAULT_*` and `/etc/default/keyboard` | Keymap names left unset in `zl.set_keyboard`. | layout `us` |
| `~/.config/otter-shell/theme.conf` | Decoration and border styling while `follow_theme` is on. | `/etc/otter-shell/theme.conf` |
