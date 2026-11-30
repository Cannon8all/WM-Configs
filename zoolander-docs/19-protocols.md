# Supported Protocols

Every Wayland global Zoolander advertises, the highest version it offers, and which globals sandboxed clients cannot see.

## Core

| Interface | Version | Notes |
|---|---|---|
| `wl_compositor` | 7 | |
| `wl_subcompositor` | 1 | |
| `wl_shm` | 3 | ARGB8888 and XRGB8888 |
| `wl_seat` | 11 | One seat, plus any remote desktop seats. Its capabilities follow the input devices. |
| `wl_output` | 4 | One per enabled output |
| `wl_data_device_manager` | 4 | |
| `wl_fixes` | 2 | |
| `xdg_wm_base` | 7 | Tiled windows hear which edges are constrained. `set_fullscreen` with an output moves the window to that output first. |
| `zxdg_output_manager_v1` | 3 | |
| `zxdg_decoration_manager_v1` | 2 | |
| `org_kde_kwin_server_decoration_manager` | 1 | The default mode follows whether server-side decorations are on in `zl.set_ssd`, and changes live with the config. |
| `zwlr_layer_shell_v1` | 5 | Privileged |
| `ext_session_lock_manager_v1` | 1 | Privileged |
| `xwayland_shell_v1` | 1 | Shown only to Zoolander's own Xwayland |

## Surfaces and presentation

| Interface | Version | Notes |
|---|---|---|
| `wp_viewporter` | 1 | |
| `wp_fractional_scale_manager_v1` | 1 | |
| `wp_single_pixel_buffer_manager_v1` | 1 | |
| `wp_content_type_manager_v1` | 1 | |
| `wp_alpha_modifier_v1` | 1 | |
| `ext_background_effect_manager_v1` | 1 | Blur behind a surface |
| `wp_tearing_control_manager_v1` | 1 | |
| `wp_fifo_manager_v1` | 1 | |
| `wp_commit_timing_manager_v1` | 1 | |
| `wp_presentation` | 2 | Presentation feedback. |
| `wp_color_manager_v1` | 3 | ICC and parametric descriptions. |
| `wp_color_representation_manager_v1` | 1 | Premultiplied and straight alpha. BT.601, BT.709 and BT.2020 in full and limited range only when the renderer imports YCbCr dma-bufs. |
| `frog_color_management_factory_v1` | 1 | Mapped onto `wp_color_manager_v1`. The last request before a commit wins. `scrgb_linear` is treated like Windows scRGB. |
| `zoolander_xwayland_bypass_manager_v1` | 1 | Zoolander's own protocol for its Vulkan layer. |

## Windows

| Interface | Version | Notes |
|---|---|---|
| `xdg_activation_v1` | 1 | Window activation. |
| `xdg_wm_dialog_v1` | 1 | |
| `xdg_system_bell_v1` | 1 | |
| `xdg_toplevel_icon_manager_v1` | 1 | |
| `xdg_toplevel_tag_manager_v1` | 1 | Window rules can match the tag. `zl.get_windows` reports it. |
| `zxdg_exporter_v2`, `zxdg_importer_v2` | 1 | |
| `zxdg_exporter_v1`, `zxdg_importer_v1` | 1 | Share handles with v2 |
| `gtk_shell1` | 7 | |
| `org_kde_kwin_appmenu_manager` | 1 | |
| `ext_foreign_toplevel_list_v1` | 1 | Privileged |
| `zwlr_foreign_toplevel_manager_v1` | 3 | Privileged. `set_rectangle` gives the minimize animation its target. |
| `hyprland_toplevel_mapping_manager_v1` | 1 | Privileged |
| `ext_workspace_manager_v1` | 1 | |
| `xdg_toplevel_drag_manager_v1` | 1 | Tab tear-off. |
| `xdg_session_manager_v1` | 1 | Only with an absolute `XDG_STATE_HOME` or `HOME` to keep sessions in. |

## Clipboard, capture and outputs

| Interface | Version | Notes |
|---|---|---|
| `zwp_primary_selection_device_manager_v1` | 1 | |
| `ext_data_control_manager_v1` | 1 | Privileged |
| `zwlr_data_control_manager_v1` | 2 | Privileged |
| `zwlr_screencopy_manager_v1` | 3 | Privileged |
| `zoolander_image_copy_capture_size_manager_v1` | 1 | Privileged. Zoolander's own protocol. `set_max_size` fits a capture session's buffer inside a maximum size, keeping the aspect ratio and never scaling up. |
| `zwlr_output_manager_v1` | 4 | Privileged |
| `zwlr_output_power_manager_v1` | 1 | Privileged |
| `wp_security_context_manager_v1` | 1 | Privileged |

## Window activation

Every other activation only marks the window urgent. A chat app that activates itself on every new message does not take focus away while you type elsewhere. The window stays urgent until it gets keyboard focus. `zoolanderctl clients` shows the urgent flag.

## Colour management

- Mastering display primaries and luminance go into the target volume, and from there into HDR metadata and the tone curve's peak. They never change the colour conversion itself.
- Content with `st2084_pq`, `hlg` or `ext_linear` counts as HDR content for `hdr = "auto"`.
- With `ext_linear`, 1.0 is the primary volume's maximum luminance. Values above it are kept, and its peak tone-maps like PQ.
- Windows scRGB keeps 1.0 at 80 cd/m², with a 10000 cd/m² target. The frog protocol's `scrgb_linear` uses the same target.
- `st240`, `log_100`, `log_316`, `xvycc` and `st428` decode with the exact inverse of the curves their standards define.

The preferred description a surface gets is the one of the output it shows on. When a surface moves to another output, or an output's description changes because HDR switched or its EDID or display settings changed, clients hear it.

A window that a `force_game_hdr` rule matches, on an output that shows SDR, gets the description the output would have in HDR mode instead: PQ with BT.2020 primaries. Zoolander converts its PQ back to SDR.

## Xwayland bypass

`zoolander_xwayland_bypass_v1` is a private Zoolander protocol. Its definition is `protocols/zoolander-xwayland-bypass-v1.xml` in Zooland. It lets an X11 client present a window's content through a `wl_surface` of its own, which can carry a `wp_color_manager_v1` description and HDR metadata where X11 cannot.

It follows gamescope's `gamescope_xwayland` protocol. Regular clients must not use it.

| Request or event | What it does |
|---|---|
| `get_window(id, x11_window)` | Follows a top-level window of Zoolander's Xwayland. |
| `mode` | `hdr` while a `force_game_hdr` rule matches the window, `x11` otherwise. |
| `set_content(id, surface, x, y)` | Makes `surface` a subsurface of the X11 window's own surface at `x`, `y`. |
| `get_app(id, app_id, title)` | Answers once with the `mode` that the window rules alone would give. |

## Remote desktop seats

- Its keyboard follows the main seat's focus, so a virtual keyboard on it types where local typing would.
- Its pointer keeps its own position. Virtual pointer input on that seat hit-tests and focuses on its own and does not move your cursor.
- Zoolander draws a software cursor for it at its pointer: the client's cursor surface, a cursor-shape theme image, or the default arrow. Captures that include cursors show it.

## Hardware

The software renderer imports no dma-bufs. On the nested and headless backends, and on DRM without Vulkan, Zoolander does not advertise `zwp_linux_dmabuf_v1` or `wl_drm`, so clients use `wl_shm` buffers.
