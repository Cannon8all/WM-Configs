# Environment Variables

## Setting variables for clients

`zl.set_env(name, value)` sets a variable for every client Zoolander starts afterwards. That covers `zl.exec_command`, `--spawn` and Xwayland. It does not change Zoolander's own environment.

```lua
zl.set_env("XDG_CURRENT_DESKTOP", "Zoolander")
zl.set_env("MOZ_ENABLE_WAYLAND", "1")
zl.set_env("XCURSOR_THEME", "Bibata-Modern-Classic")
zl.set_env("XCURSOR_SIZE", "24")
```

| Rule | Limit |
|---|---|
| Name length | 1–127 bytes |
| Name characters | No `=` and no NUL |
| Value | No NUL. `name=value` must fit in 511 bytes. |
| Entries | At most 32 per config |
| Repeated name | Replaces the earlier value |

The call returns `true` on success, `false` for invalid input or when all 32 entries are used.

Setting a variable to an empty string sets it to empty (does not unset it). Entries belong to the config, so a reload starts from an empty table.

`XCURSOR_THEME`, `XCURSOR_SIZE` and `XCURSOR_PATH` set with `zl.set_env` also change the cursor that Zoolander itself draws. They take precedence over the same variables in Zoolander's environment.

## Variables Zoolander sets for clients

Clients start with the environment Zoolander was started with. Zoolander then applies these changes:

| Name | Description | Type | Value |
|---|---|---|---|
| `WAYLAND_DISPLAY` | Zoolander's own Wayland socket. | string | `wayland-N` |
| `DISPLAY` | The X display for Xwayland. | string | `:N` |
| `XAUTHORITY` | Xauthority file for that display. | path | `$XDG_RUNTIME_DIR/zoolander-xauth-<pid>` |
| `DESKTOP_STARTUP_ID` | X11 startup notification ID. | string | Only while X display is up |
| `ZOOLANDER_WSI` | Enables Zoolander's Vulkan layer. | `1` | `1` |
| `HYPRLAND_INSTANCE_SIGNATURE`, `HYPRLAND_CMD`, `NIRI_SOCKET`, `SWAYSOCK`, `I3SOCK` | **Removed**, so clients do not talk to another compositor by accident. | — | unset |

> **Note:** Do not set `WAYLAND_DISPLAY`, `DISPLAY`, `XAUTHORITY`, `DESKTOP_STARTUP_ID` or `ZOOLANDER_WSI` with `zl.set_env`, because Zoolander adds its own values for those.

A child's environment holds at most 255 entries. If the inherited environment is larger, Zoolander drops the extra inherited entries and keeps your `zl.set_env` entries.

Zoolander does not set `XDG_CURRENT_DESKTOP`, `XDG_SESSION_TYPE` or `XDG_SESSION_DESKTOP`. Set them with `zl.set_env`, or export them before you start Zoolander.

### Vulkan layer

The `zoolander` package installs an implicit Vulkan layer, `VK_LAYER_ZOOLANDER_wsi`. It gives X11 games under Xwayland HDR on windows that a `force_game_hdr` rule matches.

| Name | Description | Default |
|---|---|---|
| `ZOOLANDER_WSI` | Set to `1` by Zoolander for every child. | `1` |
| `ZOOLANDER_WSI_DISABLE` | Set to any value, keeps the loader from loading the layer. | unset |

To keep the layer out of one game:
```
ZOOLANDER_WSI_DISABLE=1 %command%
```

To keep it out of everything:
```lua
zl.set_env("ZOOLANDER_WSI_DISABLE", "1")
-- or
zl.set_env("VK_LOADER_LAYERS_DISABLE", "VK_LAYER_ZOOLANDER_wsi")
```

## Session and paths

| Name | Description | Default |
|---|---|---|
| `XDG_RUNTIME_DIR` | Directory for the Wayland socket, control socket and Xauthority. Zoolander cannot start without it. | none |
| `WAYLAND_DISPLAY` | When set and no backend flag given, Zoolander runs nested inside that compositor. | unset |
| `XDG_CONFIG_HOME` | Base for `zoolander/init.lua`, the Otter theme and GTK/KDE settings. | `$HOME/.config` |
| `HOME` | Fallback for config, state, cache, icon and theme paths. | — |
| `XDG_STATE_HOME` | Base for `zoolander/sessions` (xdg-session-management state). Must be absolute. | `$HOME/.local/state` |
| `XDG_CACHE_HOME` | Base for the Vulkan pipeline cache. | `$HOME/.cache` |
| `XDG_SEAT` | Seat name for libinput devices on the DRM backend. | `seat0` |

## Keyboard

Zoolander builds the keymap from `zl.set_keyboard`. For each XKB name the config leaves out, it falls back to the environment, then to `/etc/default/keyboard`.

| Name | Description | Default |
|---|---|---|
| `XKB_DEFAULT_RULES` | XKB rules. | libxkbcommon default |
| `XKB_DEFAULT_MODEL` | Keyboard model. | `XKBMODEL` in `/etc/default/keyboard` |
| `XKB_DEFAULT_LAYOUT` | Layout. | `XKBLAYOUT` in `/etc/default/keyboard`, then `us` |
| `XKB_DEFAULT_VARIANT` | Layout variant. | `XKBVARIANT` in `/etc/default/keyboard` |
| `XKB_DEFAULT_OPTIONS` | XKB options. | `XKBOPTIONS` in `/etc/default/keyboard` |

## Cursors and icons

| Name | Description | Default |
|---|---|---|
| `XCURSOR_THEME` | Cursor theme. Zoolander tries this, then `default`, then `Adwaita`. | unset |
| `XCURSOR_SIZE` | Cursor size in logical pixels (multiplied by scale). | `24` |
| `XCURSOR_PATH` | Colon-separated directories searched before XDG icon directories. | unset |
| `XDG_DATA_HOME` | Icon and cursor search root. | `$HOME/.local/share` |
| `XDG_DATA_DIRS` | Icon and cursor search roots. | `/usr/local/share:/usr/share` |
| `ZL_ICON_THEME` | Icon theme for named window icons. Overrides Otter, GTK and KDE settings. | unset |

## Vulkan and rendering

| Name | Description | Default |
|---|---|---|
| `ZOOLAND_VK_VALIDATION` | `1` loads the Khronos validation layer. | off |
| `ZOOLAND_VK_TIMING` | `1` logs GPU time and frame counters once a second. | off |
| `ZOOLAND_VK_ALLOW_UNMATCHED` | `1` lets the renderer use any Vulkan device. | off |
