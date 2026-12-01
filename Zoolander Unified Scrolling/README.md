## Niri Comparison

This config aims to replicate Niri's scrolling tiling experience in Zoolander. Here's the current state:

### ✅ Working
- Scrolling layout with width presets (25%, 50%, 75%, ~100%)
- Super+r cycles column width through presets
- Super+f toggles between 50% and 100% column width
- Super+Ctrl+left/right moves columns (stays on workspace ribbon)
- Super+Ctrl+up/down moves columns to previous/next workspace
- Super+Shift+left/right focuses adjacent monitor
- Super+Shift+Ctrl+left/right moves columns to adjacent monitor
- Super+1-9 / Super+0 for absolute workspace switching
- Super+Shift+1-9 / Super+Shift+0 to move windows to workspaces
- Super+scroll wheel to cycle workspaces
- Hot corners (top-left, top-right) trigger overview
- Follow focus on mouse
- Flat mouse acceleration, no acceleration
- Steam games open fullscreen
- Screenshot save + clipboard
- Monitor auto-detection
- Column drag shrink (25% resize for easier dropping)
- Double-click 1.0-wide column resizes to 0.5 (stays tiled)
- Per-monitor workspace sets (DP-1 → ws 1-5, DP-3 → ws 6-10)
- Animation timing (120ms window moves, 225ms layout, 300ms workspace slide)

### ❌ Not Available (requires Zoolander feature additions)
- **Column height control** — columns always fill full screen height (Niri supports 0.5 height)
- **Column stacking/consume-expel** — one window per column, no vertical stacking
- **Column quartering** (Super+[ / Super+]) — no simultaneous width+height resize
- **Snap-to-preset while dragging** — pointer resize is free-form, no snapping
- **Drag-to-pan the ribbon** — camera auto-scrolls only, no manual pan
- **Spatial column overview** — overview shows workspace thumbnails, not per-column map
- **Height window rules** — no per-app height sizing
- **Fix for 1.0 → 0.999 resize floating bug** — workaround in place but not root-fixed
