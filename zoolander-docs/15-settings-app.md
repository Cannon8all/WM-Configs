# Zoolander Settings

`zoolander-settings` is a graphical settings app for Zoolander. It edits the Lua files in `~/.config/zoolander/` in place and asks the compositor to check and reload them. Only the values you change are rewritten. Comments, formatting and the rest of your code stay as you wrote them.

## Install

```bash
pikman install zoolander-settings
```

## Usage

Open **Zoolander Settings** from your app launcher, or run it from a terminal:

```bash
zoolander-settings [--zoolander PATH] [--config PATH/init.lua]
```

| Option | Description |
|---|---|
| `--zoolander PATH` | The `zoolander` binary to ask for the schema and to check the config with. Default `zoolander`. |
| `--config PATH/init.lua` | Edit this config instead of `~/.config/zoolander/init.lua`. |

Starting it again while it is open brings the open window to the front.

## Where the settings come from

The app has no built-in list of settings. It runs `zoolander --config-schema` for every setter and option: its label, description, type, range, unit and default. It then runs `zoolander --describe-config` to evaluate your config and learn each current value and the file and line that set it. So the controls always match the installed compositor.

### What you see

| What you see | Meaning |
|---|---|
| An editable control | The config writes the value as a literal, such as `gaps_in = 3`. The app rewrites that literal. |
| A locked control with **Set in file:line by code** | Code computes the value, for example from a variable or a function call. The **Open in editor** button opens that line. |
| A **Default** badge | The config does not set it, so the default applies. Changing it inserts the value into your existing call for that setter, or adds a call when there is none. |

Every changed value can be reset to its default, which removes it from the file again.

A curve or other table that several calls share by name, such as `local fluent_decel = { ... }`, is edited where the `local` defines it, so every call that uses it changes. To change one animation only, choose **Use a separate curve for this animation**. That call then gets a literal of its own when you apply.

Records the config does not have yet go after the last call of the same setter. The first output rule goes into `monitors.lua`, which the app creates and requires from `init.lua`.

## Unsaved changes and Apply

1. The app copies your whole config directory, with your edits, to `$XDG_CACHE_HOME/zoolander-settings/` and has `zoolander --describe-config` evaluate it. If the compositor refuses it, nothing is written. The app shows the error with its file and line and an **Open in editor** button.
2. It writes each changed file atomically, keeping its permissions and owner. A file it creates gets mode `0600`.

## Pages

| Section | Page | What it edits |
|---|---|---|
| **System** | Displays | `zl.output_rule` per output and the `zl.set_presentation` defaults |
| **System** | Keyboard & Shortcuts | `zl.set_keyboard`, key binds, mouse, scroll and hot-corner binds |
| **System** | Mouse & Touchpad | `zl.set_pointer` and `zl.set_floating` |
| **Look** | Windows & Borders | `zl.set_window_style` |
| **Look** | Effects | `zl.set_blur` and `zl.set_dim` |
| **Look** | Animations | `zl.set_animations_enabled`, `zl.set_animations` and every `zl.set_animation_leaf` |
| **Look** | Decorations | `zl.set_ssd` |
| **Behaviour** | Workspaces & Layouts | Layouts, layout options, workspace rules, the workspace swipe and the overview |
| **Behaviour** | Window Rules | `zl.add_window_rule` and the layer rules |
| **Behaviour** | Startup & Environment | Programs started with the session and `zl.set_env` |
| **Behaviour** | Sound | `zl.set_bell_sound` |
| **Behaviour** | XWayland | `zl.set_xwayland` |
| **Behaviour** | Graphics | `zl.set_render_gpu` |

### Displays

| Card | Settings |
|---|---|
| **Display** | On or off, primary, resolution grouped by aspect ratio, refresh rate, scale (with a custom slider) and orientation |
| **Colour & HDR** | HDR mode, bit depth, SDR brightness and saturation with a preview, and under **Advanced HDR** the SDR white and black levels, the SDR transfer function and the display's own luminance values (**Use EDID** by default) |
| **Sync** | Variable refresh rate |
| **All displays** | The `zl.set_presentation` defaults that apply wherever an output sets nothing: tearing, immediate fullscreen, direct scanout, VRR, HDR, and under **Advanced** the SDR levels and partial repaints |

### Keyboard & Shortcuts

The **Display** group has **Toggle HDR** (`zl.toggle_hdr`) and **Set HDR mode** (`zl.set_hdr`), each with an output that defaults to `focused`, and the **Media & Hardware** chip lists them.

- **Works on the lock screen** and **Repeat while held** set the `locked` and `repeating` options.
- **Description** sets the text that cheat sheets show.
- **Delete** removes the bind.

### Mouse & Touchpad

Three cards edit `zl.set_pointer`. **Pointer** has left-handed buttons, the acceleration profile and pointer speed. **Touchpad** has **Tap to click**, **Natural scrolling** and **Disable touchpad while typing**. **Focus** has focus follows mouse and **Open windows under the pointer**. Below them are **Raise on hover** and its **Raise delay** for floating windows.

### Animations

| Leaf | On | Duration | Style |
|---|---|---|---|
| `windows_in` | off | 180 ms | `slide` |
| `windows_out` | off | 180 ms | `slide` |
| `windows_move` | on | 180 ms | `slide` |
| `fade` | off | 180 ms | `slide` |
| `layers` | off | 180 ms | `slide` |
| `workspaces` | on | 180 ms | `slide` |
| `camera` | on | 170 ms | `slide` |
| `layout` | on | 180 ms | `slide` |
| `windows_minimize` | on | 250 ms | `minimize` |

### Workspaces & Layouts

| Card | What it edits |
|---|---|
| **Default layout** | The `zl.set_layout` layout, picked from a picture of each built-in layout, with the ratio, master count and axis the chosen one reads, and reduced motion |
| **Layout options** | The options of the layouts your workspaces use: Dwindle, spatial layouts, tab bars and Scrolling. |
| **Workspaces** | One row per known workspace with its output, whether it is kept while empty, and its own layout. |
| **Workspace module** | The options a module of your own takes, such as `split_workspaces.setup({ ... })` |
| **Gestures & overview** | **Workspace swipe** and **Swipe fingers**, and the overview's **Overview direction**, **Overview rail** and **Overview size** |

### Window Rules

1. Through your config's own `rule` helper, when it has one.
2. Otherwise, it copies the starter's helper into your config and calls it.
3. As a table-form `zl.add_window_rule` call when neither works.

The **Layer surfaces** card lists the layer rules per namespace: blur with its alpha threshold, no animation, and the animation style.

### Startup & Environment

**Autostart programs** lists the commands your `startup` handler runs, in order. You can edit, remove, reorder and add them when they are written as literals. **Environment variables** edits the `zl.set_env` calls.

### Sound and XWayland

**Sound** picks the bell sound. **XWayland** turns X11 support on or off and sets **Unscaled X11** (`force_zero_scaling`).
