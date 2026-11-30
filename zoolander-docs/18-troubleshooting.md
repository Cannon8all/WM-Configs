# Troubleshooting Zoolander

## Logs

```text
info(zoolander): DRM autodetect failed (...); falling back to headless
warning(zoolander_hotreload): config reload failed, keeping previous state: init.lua:12: ...
error(drm): modeset failed: ...
```

Lines from the Lua config start with `zoolander:` instead:

```text
zoolander: zl.set_blur: unknown field passes2
zoolander: zl.exec_command does nothing before compositor startup; use a startup handler or binding
zoolander: child 4242 exited with status 127 (exec may have failed)
```

## Check the running session

| What you see | What it means |
|---|---|
| `renderer="vulkan on ..."` | DRM with the Vulkan renderer. |
| `renderer="software (dumb buffers on ...: Vulkan unavailable: ...)"` | DRM without Vulkan. |
| `renderer="software"` | The nested or headless backend. |
| `config_ok=false` | The last config load failed. Run `zoolanderctl reload` to see the error. |

See [zoolanderctl](14-zoolanderctl.md) for every command.

## Debug variables

```bash
ZOOLAND_VK_TIMING=1 zoolander-session 2> ~/zoolander.log
```

[Environment variables](13-environment-variables.md) lists the other renderer debug variables.

## A hybrid laptop runs hot

This needs a discrete GPU that drives at least one display port, which `zoolander --drm-list` shows. You can also set it in the settings app under **Graphics**. The discrete GPU has its own cooling, so the processor runs cooler. It draws more power, so expect shorter battery life. See [Render GPU](04-variables.md).

## Direct scanout does not engage

With direct scanout, the display shows a fullscreen game's buffer straight from the plane and Zoolander draws nothing for that frame. It is on by default (`direct_scanout` in `zl.set_presentation`). To see whether it is active, and if not why, run:

```bash
zoolanderctl monitors
```

## Login environment is missing

The packaged `zoolander-session` wrapper loads `/etc/profile` with the POSIX `.` command before it starts Zoolander, so variables set there and in `/etc/profile.d/` reach the compositor and every client it starts. If a variable you expect is missing, set it in a file under `/etc/profile.d/`, or for clients only with `zl.set_env`.

A source install's session file runs `zoolander` directly, without the wrapper, so it does not load `/etc/profile`.

## Variables that apps or Zoolander do not see

The `zoolander` package gives `/usr/bin/zoolander` the `cap_sys_nice` file capability, so its Vulkan queue can run at high priority and composite ahead of busy games. The log line `info(vk): graphics queue global priority:` shows the priority it got. `getcap /usr/bin/zoolander` shows the capability.

- glibc removes `LD_PRELOAD`, `LD_LIBRARY_PATH`, `TMPDIR`, `MALLOC_*` and a few similar variables from Zoolander's environment at startup. Apps that Zoolander starts never see them. Set them per app instead, for example in a game's launch options or a wrapper script.
- The Vulkan loader ignores `VK_DRIVER_FILES`, `VK_ICD_FILENAMES`, `VK_LAYER_PATH` and layers under your home directory for the compositor itself. Apps are not affected.

To run without the capability, remove it with `sudo setcap -r /usr/bin/zoolander`. The queue then runs at default priority. A package upgrade puts the capability back.

## An app does not come to the front

An app that activates its own window, for example on a new chat message, only marks the window urgent. Focus moves only when the window that had keyboard focus asked for the activation, as when you click a link. `zoolanderctl clients` shows `urgent: true` for such a window until you focus it.

## Portals and screen sharing

`xdg-desktop-portal` uses `zoolander-portals.conf` only when its own environment has `XDG_CURRENT_DESKTOP=Zoolander`. Zoolander does not set that variable. Set it for clients and push it to the D-Bus environment:

```lua
zl.set_env("XDG_CURRENT_DESKTOP", "Zoolander")

zl.on("startup", function()
    zl.exec_command("dbus-update-activation-environment --systemd WAYLAND_DISPLAY DISPLAY XDG_CURRENT_DESKTOP")
end)
```

Then restart the portal service or log in again.

## Get back to a working config

If `init.lua` fails at startup, Zoolander loads its emergency config. You get Super + Return for `otter-term`, Super + D for `otter-launcher`, and Super + Shift + Q for `otter-logout`.

Save a working `init.lua` in `~/.config/zoolander/` and it loads at once. Start from the [starter config](17-example-config.md).
