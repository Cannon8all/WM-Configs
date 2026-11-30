# Window Rules

## `zl.add_window_rule(match, pattern, actions)`

Applies actions to windows it matches. `match` is `"app_id"`, `"title"` or `"tag"`. `pattern` is an exact name, or `^(...)$` where `.*` is the only wildcard and `\` escapes the next character.

Every rule that matches contributes: on/off actions add up, and for single values (content, workspace, sizes) the later rule wins.

### Match keys

To see the values for open windows:

```sh
zoolanderctl eval "local o={} for _,w in ipairs(zl.get_windows()) do o[#o+1]=w.app_id..' | '..w.title..' | '..w.tag end return table.concat(o,'; ')"
```

### Actions

| Name | Description | Type | Default |
|---|---|---|---|
| `float` | Open the window floating. | bool | `false` |
| `fullscreen` | Make the window fullscreen. | bool | `false` |
| `workspace` | Open the window on this workspace. | string | none |
| `follow` | With `workspace`, also switch to that workspace. | bool | `false` |
| `dim_around` | Dim everything behind the window. | bool | `false` |
| `no_animation` | Turn off open, close and move animations. | bool | `false` |
| `idle_inhibit` | Keep the screen awake while the window is open. | bool | `false` |
| `content` | Window content type. | enum: `"none"`, `"photo"`, `"video"`, `"game"` | `"none"` |
| `border_size` | Override global border width. | int `0..64` | global |
| `rounding` | Override global rounding. | int `0..128` | global |
| `shadow` | Override global shadow. | bool | global |
| `decorate` | Override decoration. | bool | global |
| `confine_cursor` | Confine the cursor to the window. | bool | `false` |
| `force_game_hdr` | Force HDR for this window (games). | bool | `false` |

### Examples

```lua
-- Dialog-like apps float
zl.add_window_rule("app_id", "^(zoolander-settings)$", { float = true })
zl.add_window_rule("app_id", "^(xdg-desktop-portal-gtk)$", { float = true })
zl.add_window_rule("app_id", "^(com.saivert.pwvucontrol)$", { float = true })

-- Steam games and gamescope count as games
zl.add_window_rule("app_id", "^(steam_app_.*)$", { content = "game" })
zl.add_window_rule("app_id", "^(gamescope)$", { content = "game" })

-- mpv keeps the screen awake
zl.add_window_rule("app_id", "^(mpv)$", { content = "video", idle_inhibit = true })
zl.add_window_rule("title", "^(Picture-in-Picture)$", { float = true })

-- Confine cursor for Steam games
zl.add_window_rule("app_id", "^(steam_app_.*)$", { confine_cursor = true })

-- Force HDR for games
zl.add_window_rule("app_id", "^(steam_app_.*)$", { force_game_hdr = true })

-- Match the tag a Wayland app gives a window
zl.add_window_rule("tag", "^(settings)$", { float = true })
```

### Force HDR for a game

#### X11 and Proton games

The layer loads into Vulkan programs Zoolander starts. To keep it out of a game, see the Vulkan layer environment variables.

### How rules combine

```lua
zl.add_window_rule("app_id", "^(org.gnome..*)$", { rounding = 8 })
zl.add_window_rule("app_id", "org.gnome.Calculator", { float = true, rounding = 16 })
-- Calculator floats with rounding 16. Other GNOME apps tile with rounding 8.
```

A config holds up to 128 window rules. Past that, the call raises `zl.add_window_rule: the rule table is full`.

### When rules run

| Moment | What is applied |
|---|---|
| The window maps | All actions, including `workspace`. |
| The app ID, title or tag changes | All actions. `workspace` retried only if no rule has moved the window yet. |
| An X11 window's properties change | All actions. `workspace` retried only if no rule has moved the window yet. |
| The config loads or reloads | All actions except `workspace`, for every open window. |

## Layer rules

### Blur

```lua
zl.add_layer_blur_rule("^(otter-bar)$", 0.2)
```

Blur behind a layer surface, ignoring alpha below the threshold.

### No animation

```lua
zl.add_layer_no_animation_rule("^(otter-launcher)$")
```

Show and hide at once.

### Animation style

```lua
zl.add_layer_animation_rule("^(otter-notifications)$", "slide right")
```

`style` is one of `slide`, `popin`, `fade`, `slide_left`, `slide_right`, `slide_top`, `slide_bottom`. The `layers` animation leaf sets the duration and curve.
