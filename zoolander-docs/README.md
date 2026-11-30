# Zoolander Documentation

Complete documentation for [Zoolander](https://docs.otter-shell.org/zoolander/overview), a Wayland compositor configured in Lua. Built on [Zooland](https://docs.otter-shell.org/developers/zooland/overview).

## Index

| # | Topic | File |
|---|---|---|
| 1 | [Overview](01-overview.md) | What Zoolander is, features, relationship to Zooland and Otter Shell |
| 2 | [Installing and Starting](02-installation.md) | Package install, command-line flags, portals, first launch |
| 3 | [Configuring](03-configuring.md) | Config location, Lua basics, hot reload, module system |
| 4 | [Variables](04-variables.md) | Every global setting: keyboard, pointer, presentation, blur, decorations, etc. |
| 5 | [Animations](05-animations.md) | Animation leaves, durations, curves, styles |
| 6 | [Binds](06-binds.md) | Key, mouse, scroll and hot-corner bindings |
| 7 | [Dispatchers](07-dispatchers.md) | Actions you call from binds: exec, close, float, workspace, etc. |
| 8 | [Monitors](08-monitors.md) | Output rules, modes, positions, scale, HDR, VRR, direct scanout |
| 9 | [Workspaces](09-workspaces.md) | Naming, persistence, special workspaces, split workspaces recipe |
| 10 | [Layouts](10-layouts.md) | Classic tilers, spatial layouts, layout switcher, custom Lua layouts |
| 11 | [Window Rules](11-window-rules.md) | Match by app_id/title/tag, set per-window actions, layer rules |
| 12 | [Hooks and Events](12-hooks-and-events.md) | `zl.on` events: startup, config_reloaded, output_added/removed |
| 13 | [Environment Variables](13-environment-variables.md) | Variables Zoolander reads and sets, Vulkan layer config |
| 14 | [zoolanderctl](14-zoolanderctl.md) | Control socket protocol, every command, examples |
| 15 | [Settings App](15-settings-app.md) | `zoolander-settings` GUI: pages, controls, how it edits config |
| 16 | [Lua API Reference](16-lua-api.md) | Every `zl` function and constant, grouped by topic |
| 17 | [Example Config](17-example-config.md) | Starter config file-by-file, rule helper, emergency config |
| 18 | [Troubleshooting](18-troubleshooting.md) | Logs, GPU issues, portals, recovery |
| 19 | [Supported Protocols](19-protocols.md) | Every Wayland global Zoolander advertises, colour management, Xwayland bypass |

## Quick Start

1. **Install:** `pikman install zoolander`
2. **Start:** Select "Zoolander" from your display manager, or run `zoolander-session` from a TTY.
3. **Config lives at:** `~/.config/zoolander/init.lua` (created on first start from the starter config).
4. **Edit and save** any `.lua` file in that directory to hot-reload.
5. **Check status:** `zoolanderctl status`

## Default Key Bindings (from starter config)

| Keybinding | Action |
|---|---|
| Super+Return | Open terminal (`otter-term`) |
| Super+D | Application launcher (`otter-launcher`) |
| Super+Q | Close window |
| Super+F | Toggle fullscreen |
| Super+V | Toggle floating |
| Super+Tab | Toggle overview |
| Super+Shift+Q | Logout (`otter-logout`) |
| Super+Arrow | Focus in direction |
| Super+Shift+Arrow | Move window in direction |
| Super+1–9 | Switch to workspace |
| Super+Shift+1–9 | Move window to workspace |
| Super+Ctrl+Left/Right | Cycle workspaces |
| Super+Ctrl+H | Toggle HDR |
