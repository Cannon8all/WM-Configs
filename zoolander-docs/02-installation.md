# Installing and Starting Zoolander

## Install

```bash
pikman install zoolander
```

The package pulls in `xwayland`, `libvulkan1`, `netcat-openbsd` (for `zoolanderctl`) and `seatd`. It recommends `mesa-vulkan-drivers` or another Vulkan driver.

For the portal backend that the installed portal config prefers, also install `xdg-desktop-portal-otter`.

### Installed files

| Path | Purpose |
|---|---|
| `/usr/bin/zoolander` | The compositor. |
| `/usr/bin/zoolander-session` | Session wrapper that the display manager runs. |
| `/usr/bin/zoolanderctl` | Control socket client. |
| `/usr/lib/zoolander/libzoolander_bell.so` | Plays the system bell through PipeWire. Loaded on the first ring. |
| `/usr/share/wayland-sessions/zoolander.desktop` | Session entry named **Zoolander**. |
| `/usr/share/xdg-desktop-portal/zoolander-portals.conf` | Portal backend order: `otter`, then `wlr`, then `gtk`. |
| `/usr/share/zoolander/config/` | The starter config. Copied into your config directory on first start. |

### Build from source

`install-system.sh` needs otr 0.2.2 or newer. The Debian package build asks for otr 0.2.5 or newer. You also need the other build dependencies listed in `debian/control`, and a `zooland` checkout next to the `zoolander` checkout.

The script fetches the pinned LuaJIT if it is missing, builds the compositor and the bell library as your user, and then uses `sudo` to install under `/usr/local`.

## Start a session

### From a display manager

The packaged session runs `zoolander-session`. That wrapper loads `/etc/profile` with the POSIX `.` command, then starts `/usr/bin/zoolander` with any arguments you pass.

### Command-line flags

```
zoolander [OPTIONS] [--spawn CMD [ARGS...]]
```

| Flag | Description | Default |
|---|---|---|
| `-h`, `--help` | Print usage and exit. | — |
| `--headless` | Use the headless backend. | off |
| `--headless-size=WxH` | Size of the first headless output. | `64x48` |
| `--headless-size2=WxH` | Add a second headless output. | none |
| `--drm` | Use the DRM backend on an auto-picked device. | off |
| `--drm=DEVICE` | Use the DRM backend on this device, e.g. `/dev/dri/card1`. Repeat to add devices. | — |
| `--drm-list` | List DRM candidates and exit. | — |
| `--config=PATH` | Load this Lua file instead of the default config. | — |
| `--spawn CMD [ARGS...]` | Start a client after startup. At most 16 words total. | — |

## Portals

`zoolander-portals.conf` tells `xdg-desktop-portal` to use the `otter` backend first, then `wlr`, then `gtk`. `xdg-desktop-portal` picks this file when `XDG_CURRENT_DESKTOP` is `Zoolander` in its own environment.

```lua
zl.set_env("XDG_CURRENT_DESKTOP", "Zoolander")

zl.on("startup", function()
    zl.exec_command("dbus-update-activation-environment --systemd WAYLAND_DISPLAY DISPLAY XDG_CURRENT_DESKTOP")
end)
```

## First launch

Zoolander looks for its config in this order:
1. The path given with `--config=PATH`.
2. `$XDG_CONFIG_HOME/zoolander/init.lua`, when `XDG_CONFIG_HOME` is an absolute path.
3. `$HOME/.config/zoolander/init.lua`.

When it uses the default location, Zoolander creates the `zoolander` directory (mode `0700`) if it does not exist.

### Starter config

When Zoolander starts without `--config` and the default `init.lua` does not exist, it copies the starter config from `/usr/share/zoolander/config` into the config directory and loads the copy. It copies each starter file the directory lacks and never replaces a file that exists.

### Emergency config

If the config fails to load, or `init.lua` is missing and no starter is installed, Zoolander loads the emergency config:

```lua
zl.set_layout("dwindle", 0.6, 1)
zl.set_keyboard({ repeat_rate = 50, repeat_delay = 300, numlock = true })
zl.set_pointer({ accel_profile = "flat", follow_mouse = 2 })
zl.set_presentation({ allow_tearing = false, immediate_fullscreen = false, vrr = 0, direct_scanout = false, hdr = "off" })
zl.set_ssd(false)
zl.set_blur({ enabled = false })
zl.set_animations_enabled(false)
zl.bind(zl.MOD_LOGO, zl.KEY_RETURN, function() return zl.exec_command("otter-term") end)
zl.bind(zl.MOD_LOGO, string.byte("d"), function() return zl.exec_command("otter-launcher") end)
zl.bind(zl.MOD_LOGO, string.byte("q"), function() return zl.close_window() end)
zl.bind(zl.MOD_LOGO, string.byte("f"), function() return zl.toggle_fullscreen() end)
zl.bind(zl.MOD_LOGO + zl.MOD_SHIFT, string.byte("q"), function() return zl.exec_command("otter-logout") end)
zl.bind(zl.MOD_LOGO, string.byte("1"), function() return zl.workspace("1") end)
zl.bind(zl.MOD_LOGO, string.byte("2"), function() return zl.workspace("2") end)
zl.bind(zl.MOD_LOGO, string.byte("3"), function() return zl.workspace("3") end)
zl.bind(zl.MOD_LOGO, string.byte("4"), function() return zl.workspace("4") end)
zl.bind(zl.MOD_LOGO, string.byte("5"), function() return zl.workspace("5") end)
zl.on("startup", function() zl.exec_command("otter-wallpaper"); zl.exec_command("otter-bar") end)
```

The emergency config has no quit binding of its own. If the Otter apps are not installed, quit over the control socket:

```bash
WAYLAND_DISPLAY=wayland-1 zoolanderctl quit
```
