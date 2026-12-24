# IceWM setup and resize checks

See the [installation instructions](../README.md#icewm-session) for the desktop packages, theme generation and login steps.

## Panel

The native [IceWM taskbar](https://ice-wm.org/man/icewm-preferences.html) groups windows by WM_CLASS. The [toolbar](../.config/icewm/toolbar) puts Firefox, Files and Settings first. With `TaskBarWorkspacesLeft=1` and `PagerShowPreview=0`, four numbered buttons follow the shortcuts and precede grouped applications. Spaces in `WorkspaceNames` widen the click targets. The active number is bold on a blue highlight. IceWM draws the tray, battery percentage and clock using its own spacing.

IceWM’s native autohide reveals the panel at the bottom edge, including over fullscreen windows. It hides when the pointer leaves, even on an empty desktop. Both delays are zero. The [Orchis generator](../.local/bin/orchis-icewm) sets the panel background to 65% opacity and leaves icons, text and active buttons opaque. Picom supplies the background blur.

The Settings shortcut opens the native root menu and selects the submenu immediately above Logout. The clock launches a GTK calendar popup and releases its input grab when dismissed. The [calendar](../.local/bin/icewm-calendar) reads the top of the visible taskbar because an auto-hidden panel reserves no space in the monitor work area.

IceWM owns the XEmbed tray. The shared [snixembed service](../.config/systemd/user/snixembed.service) handles StatusNotifier icons and makes their menus available to Rofi. The setup needs no external panel.

## Menus and tooltips

The generated themes use Orchis Compact’s GTK menu backgrounds and neutral hover colors. IceWM sizes rows from the font and icon slot. [orchis-icewm](../.local/bin/orchis-icewm) centers 22 px Flat Remix icons in transparent 32 px squares, leaving 5 px of padding on each side. With Noto Sans 10, the rows measure 36 px at the configured DPI. IceWM finds the built-in Programs and Settings icons by name in the theme’s `icons` directory. The [custom menu](../.config/icewm/menu) uses separate `menu-*` icons to keep panel shortcuts at their usual size.

The 9 pt tooltips use white text on a dark background at 90% opacity. Picom rounds the corners and hides the fixed black outline only on IceWM’s own tooltips.

## Title bar and controls

The 32 px title bar matches Muffin with Orchis Compact. GTK renders Flat Remix’s symbolic icons at 16 px. The visible close and maximize marks measure 8×8 px and minimize measures 6×2 px. Each button occupies a 32 px slot. Picom matches the 37 px top extent, which includes the 5 px resize area above the title bar.

## Why the resize area is 5 px

With zero borders, IceWM 4.1 [removes the pointer windows used for resizing](https://github.com/ice-wm/icewm/blob/4.1.0/src/decorate.cc#L381-L421). Increasing the corner size alone cannot recover them. [Xfce users describe the same difficulty aiming at a 1 px edge](https://forum.xfce.org/viewtopic.php?id=6113) and suggest widening the target using transparent theme images.

The [Orchis generator](../.local/bin/orchis-icewm) sets both [border dimensions](https://ice-wm.org/manual/icewm-11.html) to 5 px. Black pixels at alpha 12/255 stay above the IceWM Imlib2 [mask cutoff](https://github.com/ice-wm/icewm/blob/4.1.0/src/yimage2.h#L9) of 10. Fully transparent pixels can fall outside the input shape. The [preferences](../.config/icewm/preferences) enable alpha blending. [Picom](../.config/picom/picom.conf) draws the shadow under the translucent resize area with `full-shadow`. The [GLX shader](../.config/picom/icewm-frame.glsl) hides the tint of the outer 5 px during compositing. IceWM still receives edge drags. Maximizing hides the frame. If the title height changes, update the frame dimensions in the rule. If the border width changes, also update the shader cutoff.

The [IceWM profile](../.config/picom/ICEWM.conf) uses a 22 px shadow radius at 23% opacity. The X offset of −22 centers the shadow horizontally. The Y offset of −10 shifts it 12 px down. These settings apply to all Picom shadows in this session.

Picom disables background blur for windows with the IceWM frame extents `5, 5, 37, 5`. This keeps the transparent resize strip clear even when an app omits its opaque region, as IceWM’s WindowList does. Translucent content inside this frame stays transparent without blur. The panel and Rofi keep their blur because they have no such frame.

Firefox draws its own title bar. When `_NET_WM_OPAQUE_REGION` starts at `5, 5`, Picom disables background blur and the shader hides the GTK margin around the browser. Maximized Firefox reports `0, 0` and keeps its full content area.

GTK applications with their own title bars handle the pointer themselves. [Xsession](../.xsessionrc) sets 5 px of padding around GTK 3 solid decorations, matching the 42 px Orchis Compact header and the current body color. GTK 4 uses a translucent 6 px CSS border. The session restores normal theme behavior on i3 and Cinnamon login.

For GTK 4 windows without an IceWM title bar, Picom checks where the first opaque rectangle begins. Evince reports `16, 6` because its top corners are rounded. The rule uses the 6 px vertical inset to select the shader's `RESIZE_MARGIN` and disable blur. Keep both values in sync with the CSS border. Maximizing removes the inset.

GTK 4 on X11 marks tooltips and popovers as `menu`. The rule after the general menu rule identifies these transparent, unmanaged popups by their ARGB visual and `_NET_WM_USER_TIME_WINDOW`. GTK draws their corners and shadow. Picom would otherwise shadow the entire rectangular surface, including the transparent padding.

## Regression checks

Tested in IceWM 4.1.0 on isolated X displays with Picom and the installed Orchis assets.

| Check | Observed result |
| --- | --- |
| Overlap Alacritty and Firefox | Neither window showed a painted resize strip. Right-edge and corner drags worked in both. |
| Open WindowList with Ctrl+Alt+Esc over a checkerboard, then reveal the panel and launch Rofi | The checkerboard stayed sharp under the 5 px resize edges and blurred behind the panel and Rofi. |
| Drag the right edge of xterm | The 1 px frame worked only on its one pixel. The 5 px frame worked at offsets 0, 2 and 4 from the client edge. |
| Drag each of four edges and four corners | Each edge changed one dimension. Each corner changed both. |
| Maximize and restore | `_NET_FRAME_EXTENTS` changed from `5, 5, 37, 5` to `0, 0, 32, 0` and back. |
| Switch to the dark theme | The frame dimensions persisted and a corner drag still resized the window. |
| Drag the right edge and bottom-right corner of GTK 3 and GTK 4 header-bar windows | Both resized with the left mouse button. |
| Hover over Evince and plain GTK 4 windows with and without a header bar, then open a GTK 4 popover | Tooltips and the popover kept their native shadows without an extra rectangle. |
| Open multiple xterms and click the shared task button | IceWM showed a list of the windows. |
| Click each workspace number, scroll the switcher and use Super+1 and Super+4 | All selected the corresponding desktops in both themes. |
| Click Settings | The native Settings submenu opened. |
| Click the clock | The calendar appeared above it. Both Escape and an outside click dismissed it. |

To repeat the frame check, run `xprop _NET_FRAME_EXTENTS` and click a restored window with an IceWM title bar. GTK header-bar windows can correctly report zero. Check those by dragging just inside the visible outline. Custom client decorations can vary. Super+right-drag and Alt+F8 remain available.
