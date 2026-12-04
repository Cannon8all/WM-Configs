# Zoolander Unified Scrolling

A unified single-file Zoolander window manager configuration built around the **scrolling layout**.

## Layout

- Every workspace uses the scrolling layout — a horizontal ribbon of columns that scrolls continuously
- 10 workspaces split across 2 monitors: **DP-1** (1–5), **DP-3** (6–10)
- Each monitor has its own independent ribbon; columns never cross between monitors or outside their assigned workspace range
- Columns can be shifted within a ribbon, moved to adjacent workspaces on the same monitor, or pushed to another monitor entirely
- Column width presets cycle through 25%, 50%, 75%, 100%

## Navigation

- `Super+1–9` and `Super+0` jump to workspaces 1–10
- `Super+Ctrl+1–9` and `Super+Ctrl+0` move the focused column to workspaces 1–10
- `Super+Up/Down` switch to the previous/next workspace
- `Super+PgUp/PgDn` cycle to the previous/next workspace
- `Super+Scroll` cycle workspaces

## Window Management

- `Super+Q` close, `Super+V` float, `Super+A` pin, `Super+F` fullscreen
- `Super+arrows` focus direction, `Super+Shift+arrows` focus adjacent monitor
- Super-drag to move windows, Super-right-drag to resize

## Apps & Tools

- `Super+Return` terminal, `Super+Space` launcher, `Super+B` Firefox
- `Super+M` system monitor, `Super+Shift+F` file manager
- `Super+Tab` overview, `Super+Alt+Tab` cycle focus regions
- `Super+Alt+Return` layout primary action, `Super+Ctrl+Return` inspect window, `Super+Ctrl+Space` layout commands
- `Super+Ctrl+= / - / 0` zoom in / out / reset
- `Super+H` toggle HDR, `Super+Ctrl+Escape` reload config, `Ctrl+Alt+Del` logout

## Media & System

- `XF86AudioPlay/Stop/Prev/Next` — playback controls
- Volume and brightness OSD keys
- `Print` / `Ctrl+Print` / `Shift+Print` / `Ctrl+Shift+Print` — screenshots to clipboard + dated file in `~/Pictures/Screenshots/`