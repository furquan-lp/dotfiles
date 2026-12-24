# Syed's Dotfiles

Debian testing on X11 with **i3** for tiling and **IceWM** for floating windows. Both sessions share Rofi, light and dark themes, BitDay wallpapers, notifications, clipboard history and screen locking.

[Setup](#setup) · [System files](#system-files) · [Desktop setup](#desktop-setup) · [i3](#i3-session) · [IceWM](#icewm-session) · [Shared controls](#shared-controls) · [Rofi](#rofi-launcher) · [Clipboard](#clipboard-history-clipmenu) · [Themes](#desktop-lightdark-switching) · [Wallpaper](#wallpaper-bitday) · [Cinnamon](#cinnamon) · [Neovim](#my-neovim-cheatsheet) · [tmux](#my-tmux-cheatsheet)

## Setup

### Link the dotfiles

GNU Stow links files from `~/dotfiles` into your home directory. The clone command uses GitHub SSH access. Create the writable directories first so installed binaries, generated themes, Neovim’s lockfile and systemd enablement links stay outside the checkout.

```sh
sudo apt install git stow tmux fzf starship git-delta xclip wmctrl xdotool neovim
git clone git@github.com:furquan-lp/dotfiles.git ~/dotfiles
mkdir -p ~/.local/bin ~/.local/lib ~/.local/share/applications ~/.local/share/backgrounds \
  ~/.local/share/cinnamon/applets ~/.config/systemd/user ~/.config/gtk-3.0 ~/.config/autostart \
  ~/.config/dunst ~/.config/nvim ~/.config/icewm
cd ~/dotfiles
stow --simulate --verbose .
```

Review the preview before linking. Back up conflicting files such as `~/.bashrc` and `~/.gitconfig`. Check the Git identity and credential username in [`.gitconfig`](.gitconfig) and the absolute `PNPM_HOME` in [`.bashrc`](.bashrc). [Stow’s ignore list](.stow-local-ignore) excludes the README, `docs/`, `etc/`, `.config/vim` and backup names ending in `bak` or `old`. Stow can also link untracked files.

```sh
cd ~/dotfiles
stow .
```

Open a new terminal to load Bash’s aliases and `PATH`. Repeat the preview and linking steps when a pull adds files. Review the optional [system files](#system-files) separately.

### Bash and Git

Interactive Bash uses vi editing, fzf bindings and the [Starship prompt](.config/starship.toml). It adds `~/.local/bin` to `PATH`, loads `~/.bash_aliases` and NVM when present, and [starts tmux](#my-tmux-cheatsheet) in matching terminals. The shell directs Go and Cargo to install executables under `~/.local/bin`.

| Command | Action |
| --- | --- |
| `xcopy` | Copy standard input to the X11 clipboard. |
| `xt80x24`, `xt80x43`, `xt132x43` | Request a fixed pixel size for the active window using `wmctrl` and `xdotool`. |
| `nvi`, `svim` | Use the [minimal Neovim profile](#profiles) directly or through `sudoedit`. Check the editor path for `svim` first. |
| `tmuxt2` | Open a new session on the [second tmux server](#status-and-theme). |

Git uses `delta` for diffs and interactive staging, `zdiff3` conflict markers and Neovim as its editor. In delta, `n` and `N` move between diff sections.

## System files

Stow skips [`etc/`](etc/). Review these machine-wide settings and copy the files you want into `/etc`. Repeat the copy after editing them in the checkout.

| File under `etc/` | Effect |
| --- | --- |
| [`systemd/logind.conf.d/power-key.conf`](etc/systemd/logind.conf.d/power-key.conf) | A power-button press suspends the machine when logind handles it. |
| [`X11/xorg.conf.d/50-touchpad.conf`](etc/X11/xorg.conf.d/50-touchpad.conf) | Enables tap-to-click, tap-and-drag, natural scrolling and disable-while-typing on libinput touchpads in X11. |
| [`UPower/UPower.conf.d/60-battery-low.conf`](etc/UPower/UPower.conf.d/60-battery-low.conf) | Sets the low-battery threshold to 10%. Critical and action thresholds are unchanged. |

```sh
cd ~/dotfiles
sudo install -Dm644 etc/systemd/logind.conf.d/power-key.conf /etc/systemd/logind.conf.d/power-key.conf
sudo install -Dm644 etc/X11/xorg.conf.d/50-touchpad.conf /etc/X11/xorg.conf.d/50-touchpad.conf
sudo install -Dm644 etc/UPower/UPower.conf.d/60-battery-low.conf /etc/UPower/UPower.conf.d/60-battery-low.conf
sudo systemctl restart upower
```

Start a new X session for the touchpad settings. Reboot to apply the power-key change.

## Desktop setup

Start with a working X11 login through LightDM, a systemd user session and either PipeWire with `pipewire-pulse` or PulseAudio. After [linking the dotfiles](#link-the-dotfiles), follow these steps for either window manager.

1. Install the shared packages and fonts below and the packages for your chosen desktop.
2. Install the [theme assets](#desktop-lightdark-switching) and run the generators. For IceWM, check the [Firefox shortcut](#icewm-session) too.
3. Extract the [BitDay images](#wallpaper-bitday) and [build clipmenu](#install-clipmenu) if using those services.
4. Enable the [session services](#session-services), log out, then choose **i3** or **IceWM Session** in LightDM.

### Packages and fonts

The theme script writes Cinnamon, GNOME and XApp settings in both sessions. Keep their schema packages installed even on a machine without Cinnamon. `cinnamon-settings-daemon` supplies `csd-clipboard`.

```sh
sudo apt install i3lock dex snixembed xss-lock picom xwallpaper imagemagick \
  xsettingsd xdg-desktop-portal xdg-desktop-portal-gtk gnome-keyring mate-polkit \
  xautolock upower poweralertd brightnessctl playerctl dunst pulseaudio-utils util-linux \
  network-manager network-manager-applet nm-connection-editor python3-gi gir1.2-glib-2.0 \
  gir1.2-nm-1.0 bluez blueman rofi alacritty xsel cinnamon-settings-daemon \
  cinnamon-common cinnamon-desktop-data xapps-common gsettings-desktop-schemas \
  dbus-bin libglib2.0-bin x11-utils x11-xserver-utils x11-xkb-utils procps psmisc \
  fonts-noto-core fontconfig breeze-cursor-theme qt5-gtk-platformtheme qt6-gtk-platformtheme \
  xdg-utils unzip
```

Install either or both desktops. IceWM uses `i3lock` for locking and can run independently of i3.

```sh
# i3
sudo apt install i3-wm i3status

# IceWM
sudo apt install --no-install-recommends icewm libgtk-3-bin nemo gir1.2-gtk-3.0 \
  gir1.2-gdkpixbuf-2.0 librsvg2-common
```

Install `DroidSansMNerdFont-Regular.otf` and `DroidSansMNerdFontPropo-Regular.otf` from [DroidSansMono Nerd Fonts](https://www.nerdfonts.com/font-downloads) in `~/.local/share/fonts/` and run `fc-cache -f`. Alacritty uses the regular face. i3bar uses Propo for icons alongside Noto Sans.

### Session services

Run these commands as the desktop user. Omit the optional units you skipped. The next matching login starts the enabled services. The theme service generates the configuration that xsettingsd reads at startup.

```sh
systemctl --user daemon-reload
systemctl --user enable theme-switch.service theme-switch.timer picom.service \
  xsettingsd.service snixembed.service csd-clipboard.service

# i3 only
systemctl --user enable i3-focus-last.service i3-nm-applet.service

# Optional wallpaper, clipboard history and battery idle suspend
systemctl --user enable bitday-wallpaper.service clipmenud.service battery-idle-suspend.service
```

The [i3 login script](.local/bin/i3-session) and [IceWM startup hook](.config/icewm/startup) call [`wm-session-start`](.local/bin/wm-session-start). It exports the display and desktop to systemd and D-Bus, starts the [lock watcher](#locking) for this login and activates the desktop target. Then `dex` launches XDG autostart entries, including the authentication agent.

Both [i3](.config/systemd/user/i3-session.target) and [IceWM](.config/systemd/user/icewm-session.target) pull in [`wm-session.target`](.config/systemd/user/wm-session.target). This target starts `poweralertd`, the enabled shared services and `graphical-session.target`. The latter runs theme switching and clipboard history. At logout, the i3 script or [IceWM shutdown hook](.config/icewm/shutdown) stops the desktop target and lock watcher. Log out before switching desktops. Concurrent sessions under one account share the same user service manager and D-Bus session bus.

### Installation checks

In the new session, use Bash to check the targets, [Picom](#compositor-picom), tray and lock watcher. Expect one `xss-lock` sleep inhibitor for the session. In i3, also check `systemctl --user is-active i3-focus-last.service i3-nm-applet.service`.

```bash
systemctl --user is-active "${XDG_CURRENT_DESKTOP,,}-session.target" wm-session.target \
  picom.service snixembed.service "i3-lock@$XDG_SESSION_ID.service"
systemctl --user --failed
systemd-inhibit --list
journalctl --user -b -u theme-switch -u picom -u snixembed
```

Check the i3 config with `i3 -C -c ~/.config/i3/config`. After changing unit files, run `systemctl --user daemon-reload` and restart the affected units.

## i3 session

[The i3 config](.config/i3/config) uses **Super** (the Windows key) as `$mod`. Hold Super to show the bottom bar. Urgent workspaces also reveal it. See [shared controls](#shared-controls) for audio, notifications and locking and [Rofi](#rofi-launcher) for applications and device menus.

| Shortcut | Action |
| --- | --- |
| `Super+h/j/k/l` or `Super+Arrow` | Focus left, down, up or right. Add `Shift` to move the window. |
| `Super+Tab` | Return to the previous window on this workspace, including floating windows. |
| `Super+a` | Focus the parent container. |
| `Super+b` / `Super+v` | Set the next split to horizontal or vertical. |
| `Super+s` / `Super+w` / `Super+e` | Stack, use tabs or toggle the split direction. |
| `Super+f` / `Super+Shift+q` | Toggle fullscreen or close the window. |
| `Super+Shift+Space` / `Super+t` | Toggle floating or switch focus between tiled and floating windows. |
| `Super+1` through `Super+0` | Switch to workspaces 1 through 10. Add `Shift` to send the window there. |
| `Super+Shift+Minus` / `Super+Minus` | Move to the scratchpad or show a scratchpad window. |
| `Super+r` | Resize using `h/j/k/l` or arrows. Exit with `Enter`, `Esc` or `Super+r`. |
| `Super+Shift+c` / `Super+Shift+r` | Reload the config or restart i3 in place. Login commands run once per session. |
| `Super+Shift+e` | Ask to exit i3 and end the X session. |

[`i3-focus-last`](.local/bin/i3-focus-last) tracks recent focus events for `Super+Tab`. After focusing a parent it treats the last focused child as current. Restarting i3 resets the history, so the first switch uses the layout tree’s focus order.

* Focus follows clicks and keyboard commands. Hold Super to drag a floating window. Tiled windows have a one-pixel border that disappears for a lone window. Floating windows have no border.
* [i3status](.config/i3status/config) shows Wi-Fi, volume, battery percentage relative to the last full charge, remaining time and the clock. The tray appears on the primary output.

## IceWM session

Choose **IceWM Session** in LightDM after [desktop setup](#desktop-setup). The [startup hook](.config/icewm/startup) launches `nemo-desktop` once per login to show desktop icons. Right-click the desktop for Nemo’s context menu.

Press `Super+A` to open the [IceWM menu](.config/icewm/menu). **Applications** opens Rofi. The menu also has a window switcher, terminal, files, volume controls, network and Bluetooth menus, clipboard history and display settings.

Move the pointer to the bottom edge to reveal the panel, even in fullscreen. It hides when the pointer leaves. The panel background is 25% opaque with Picom blur. Icons, text and active buttons stay opaque.

| Panel control | Action |
| --- | --- |
| Firefox, Files, Settings | Launch Firefox, open Nemo or jump to the [IceWM Settings submenu](.local/bin/icewm-settings). |
| Workspace numbers 1–4 | Click or scroll to switch. Blue marks the active workspace. |
| Grouped application icons | Select a window from the group. |
| Clock beside the tray and battery | Click for a [calendar](.local/bin/icewm-calendar). Press Escape or click outside to dismiss it. |
| Far-right strip | Show the desktop. |

The [toolbar](.config/icewm/toolbar) runs `gtk-launch firefox`. It requires a `firefox.desktop` launcher, which this repository does not supply. If your browser uses a different desktop ID, change the last argument on the Firefox line to match it, for example `firefox-esr` for `firefox-esr.desktop`.

### Window controls

The [preferences](.config/icewm/preferences) define window actions and [keys](.config/icewm/keys) launch programs. The [shared controls](#shared-controls) and [Rofi shortcuts](#rofi-launcher) work here too.

| Action | Control |
| --- | --- |
| Move | Drag the title bar or hold `Super` and left-drag inside the window. |
| Resize | Drag an edge or corner of a restored window, or hold `Super` and right-drag near a corner. |
| Resize by keyboard | Press `Alt+F8`, use the arrows and press `Enter`. |
| Tile left or right | `Super+Left` / `Super+Right` |
| Maximize or restore | `Super+Up` / `Super+Down` |
| Switch windows on this workspace | Tap `Super+Tab` to return to the previous window. Hold `Super` and press `Tab` to cycle forward or `Shift+Tab` to cycle backward. |
| Change workspace | `Super+1` through `Super+4`. Add `Shift` to take the window along. |
| Open the IceWM menu | `Super+A` |
| Show IceWM’s native WindowList | `Ctrl+Alt+Esc` |
| Toggle fullscreen | `Super+F` |
| Close | `Alt+F4` or `Super+Shift+Q` |
| Lock | `Super+L` |
| Restart IceWM or log out | `Super+Shift+R` / `Super+Shift+E` |

Both [Orchis themes](#desktop-lightdark-switching) use a dark 32 px title bar with close, minimize and maximize on the left. Grab just **outside** the visible edge of an IceWM frame or just **inside** a GTK header-bar window. Keep `Alpha=1` and Picom enabled. Setting the IceWM border size to zero disables mouse resizing at the edges.

[The Picom shader](.config/picom/icewm-frame.glsl) hides the 5 px resize border while keeping the drop shadow. Windows with this frame retain transparency without background blur. [`.xsessionrc`](.xsessionrc) writes separate GTK resize styles at login. See the [frame and panel checks](docs/icewm-plan.md) for testing and dimensions.

## Shared controls

In both i3 and IceWM, `Super+Enter` opens Alacritty and `Alt+Enter` toggles its fullscreen mode. The US keyboard layout uses Right Alt as AltGr, with `AltGr+4` for ₹. Key repeat starts after 500 ms at 33 repeats per second.

### Locking

Choose **Lock Screen** in Rofi or run `loginctl lock-session`. `xss-lock` also handles suspend and the X screensaver, set to 15 minutes of inactivity. The screen powers down after 16 minutes idle.

If [`i3-lock@.service`](.config/systemd/user/i3-lock@.service) cannot start, the login script launches `xss-lock` directly. Systemd restarts a failed supervised watcher after any surviving locker exits.

[`i3-lock`](.local/bin/i3-lock) dismisses the user’s Rofi menus on the current display, passes the sleep inhibitor to `i3lock` and retries locker failures. The inhibitor has a timeout. A persistent keyboard or pointer grab can still delay locking beyond that timeout.

In both i3 and IceWM, each monitor shows a white padlock above the password indicator on a blurred, dimmed [BitDay](#wallpaper-bitday) background. The wallpaper service prepares `$XDG_RUNTIME_DIR/bitday-lock.png` whenever the wallpaper or display layout changes, so locking never waits for ImageMagick. `i3lock` keeps that image until unlock. If the image is unavailable, it locks with a solid dark background.

### Compositor (Picom)

[`picom.service`](.config/systemd/user/picom.service) selects a desktop profile for Picom 13. The [i3 profile](.config/picom/i3.conf) links to the [shared GLX configuration](.config/picom/picom.conf) with vsync, shadows, fades and background blur. The [IceWM profile](.config/picom/ICEWM.conf) adds a softer shadow offset 12 px down.

Rofi uses 12 px corners. Dunst and standard GTK popup menus use 9 px corners. Menus and tooltips appear immediately. After editing the profile or shader, reload it with `systemctl --user restart picom.service`.

### Notifications (Dunst)

D-Bus starts Dunst on demand. [`dunstrc`](.config/dunst/dunstrc) displays up to five notifications at the top right of the monitor with keyboard focus. Low urgency lasts five seconds, normal lasts eight and critical stays until dismissed. The history holds 30 notifications.

| Shortcut or mouse button | Action |
| --- | --- |
| `Super+n` / right click | Close the newest notification or the one clicked. |
| `Super+Ctrl+n` / middle click | Close all. |
| `Super+grave` | Recall the last notification from history. |
| `Super+Shift+grave` | Show actions for the newest notification in Rofi. |
| Left click | Run the default action and close the notification. |

### Hardware keys

[`osd`](.local/bin/osd) updates one Dunst popup per control. It disappears after 1.5 seconds and stays out of notification history.

* Volume keys adjust the default output in five-percentage-point steps up to 100%. Raising volume unmutes it. Speaker and microphone mute keys toggle the default output and input independently.
* Brightness keys adjust the backlight by 5% and keep the minimum above zero.
* Play and Pause both toggle playback. Next and Previous skip tracks. `playerctl` targets the first listed player.

### Battery

`poweralertd` reports charger changes and UPower warnings. The [optional UPower setting](#system-files) sets the low threshold to 10%. **This laptop reports `PowerOff` as its critical action.** Check `upower -d` on your machine and save work before the action threshold.

After an hour idle, `xautolock` runs [`battery-idle-suspend`](.local/bin/battery-idle-suspend) if the service is enabled. It suspends only with a discharging system battery and no online external supply. Peripheral batteries are ignored. Unknown power states skip suspend. Unplugging after an idle check on AC does not trigger an immediate suspend.

## Rofi launcher

[`rofi-launcher`](.local/bin/rofi-launcher) reads the [desktop mode](#desktop-lightdark-switching) on each launch. It uses `kanagawa-wave` in dark mode and Rofi’s bundled `gruvbox-light` otherwise. [`compact.rasi`](.config/rofi/themes/compact.rasi) sets the layout and 75% background opacity. [`rofi-dmenu`](.local/bin/rofi-dmenu) uses the same styling for scripted menus.

| i3 and IceWM | Opens |
| --- | --- |
| `Super+D` | Applications. Press again to close. |
| `Super+Space` | Open windows |
| `Ctrl+Alt+V` | [Clipboard history](#clipboard-history-clipmenu) |
| `Super+Shift+T` | [Tray menus](.local/bin/rofi-tray) |
| `Super+Shift+N` | [Wi-Fi](.local/bin/rofi-wifi) |
| `Super+Shift+B` | [Bluetooth](.local/bin/rofi-bluetooth) |

### Tray and device menus

* **Tray.** Search for an application’s **Open** action or a submenu item. [snixembed](.config/systemd/user/snixembed.service) provides the StatusNotifier watcher and displays tray icons. Applications that only use XEmbed appear in the tray but have no D-Bus menu for Rofi.
* **Wi-Fi.** Connect, disconnect, toggle Wi-Fi or forget a saved network. Scans append new networks as they appear. New personal networks prompt for a password. **More settings** opens `nm-connection-editor` for hidden, enterprise and other advanced connections.
* **Bluetooth.** Select a paired device to connect or disconnect. **Scan for new devices** lets you pair, trust and connect a new device. The menu also supports removing devices and turning Bluetooth on or off. `blueman-applet` handles pairing prompts.

In i3, [`i3-nm-applet.service`](.config/systemd/user/i3-nm-applet.service) runs a hidden NetworkManager applet for authentication. The [autostart entry](.config/autostart/nm-applet.desktop) excludes i3 and allows the regular applet in IceWM. i3 floats and centers NetworkManager and Blueman settings windows.

To hide Blueman’s tray icon, check `gsettings get org.blueman.general plugin-list`. For an empty list, run `gsettings set org.blueman.general plugin-list '["!StatusIcon"]'`. Otherwise add `!StatusIcon` while preserving the existing entries.

### Session actions

Search the application list for **Lock Screen**, **Log Out**, **Restart** or **Shut Down**. The [desktop entries](.local/share/applications) select commands by desktop. Locking is immediate. IceWM confirms logout itself. i3 logout and both desktops’ power actions use [`rofi-confirm`](.local/bin/rofi-confirm) with **No** selected.

**Restart reboots the computer.** Use `Super+Shift+R` to restart only the window manager.

## Clipboard history (clipmenu)

**Ctrl+Alt+V** opens text history in Rofi. [`clipmenu.conf`](.config/clipmenu/clipmenu.conf) records explicit CLIPBOARD copies such as `Ctrl+C`, terminal `Ctrl+Shift+C` and Neovim `"+y`. It deduplicates entries and skips PRIMARY (select and middle-click).

**History persists across reboots in plaintext.** No password-manager exclusion is configured. Before copying sensitive text, run `clipctl disable`. Clear the current selection with `xsel --clipboard --clear` before running `clipctl enable`. Use `clipctl status` to check recording and `clipctl cache-dir` to locate the history under `~/.local/state/`.

### Install clipmenu

Build [clipmenu](https://github.com/cdown/clipmenu#manual-installation) outside the checkout. The [service](.config/systemd/user/clipmenud.service) and [Rofi wrapper](.local/bin/clipmenu-rofi) expect the executables in `~/.local/bin`.

```sh
sudo apt install build-essential libx11-dev libxfixes-dev rofi xsel
mkdir -p ~/src ~/.local/state
git clone https://github.com/cdown/clipmenu.git ~/src/clipmenu
make -C ~/src/clipmenu PREFIX="$HOME/.local" install
```

Enable `clipmenud.service` with the [session services](#session-services). To start it in an existing graphical session, run `systemctl --user start clipmenud.service`. Disable any other clipboard history manager.

### Using the history

| In the menu | Effect |
| --- | --- |
| `Enter` | Copy the selected text to CLIPBOARD for pasting. |
| `Esc` | Close the menu without selecting a copy. |
| `Shift+Delete` | Delete the highlighted entry and reopen at the same row. |
| `Ctrl+Shift+Delete` | Open the clearing menu with **Cancel** selected. |
| **Clear history and clipboard** | Clear the active CLIPBOARD selection, then delete the history. |
| **Clear history only** | Keep the current copy available. It can return to history when `clipmenud` restarts. |

[`clipmenu-clip`](.local/bin/clipmenu-clip) saves and restores PRIMARY text when selecting an entry. It cannot restore non-text PRIMARY data. Both clearing options leave PRIMARY alone. In i3 and IceWM, `csd-clipboard.service` retains the formats that applications hand over on exit, including file copies. History and the active clipboard are separate.

Use `clipdel -d '<regex>'` to delete matching history entries. Deleting history leaves copies held by other applications intact.

## Desktop light/dark switching

[`theme-switch`](.local/bin/theme-switch) selects light at 06:00 and dark at 18:00 local time. The [service](.config/systemd/user/theme-switch.service) runs at graphical login and the [timer](.config/systemd/user/theme-switch.timer) handles scheduled changes. Run `theme-switch light` or `theme-switch dark` to override the mode until the next automatic run. Use `theme-switch auto` to return to the clock immediately.

### Theme assets

Install [Orchis](https://github.com/vinceliuice/Orchis-theme) under `~/.themes/` and [Flat Remix](https://github.com/daniruiz/flat-remix) under `~/.local/share/icons/`. The scripts expect these directory names.

| Resource | Light | Dark |
| --- | --- | --- |
| GTK 3 and Cinnamon | `Orchis-Compact` | `Orchis-Dark-Compact` |
| GTK 4 CSS source | `Orchis-Light-Compact` | `Orchis-Dark-Compact` |
| Desktop icons | `Flat-Remix-Black-Light` | `Flat-Remix-Grey-Dark` |

IceWM also needs **`Flat-Remix-Black-Dark`** for menu and toolbar icons in both modes. If `Flat-Remix-Black-Light-darkPanel` exists, IceWM uses it for daytime GTK icons so tray icons remain visible on the dark panel.

Back up custom `gtk.css`, `gtk-dark.css` and `assets` under `~/.config/gtk-4.0/` before generating the combined stylesheet. Move an existing real `assets` directory aside so the generator can create its symlink. Run these commands after installing or updating the theme assets.

```sh
~/.local/bin/orchis-adw-combine

# IceWM only
~/.local/bin/orchis-icewm
```

[`orchis-adw-combine`](.local/bin/orchis-adw-combine) combines both GTK 4 palettes and imports the session’s resize styles. [`orchis-icewm`](.local/bin/orchis-icewm) builds title bars, panel backgrounds, padded menu icons and tooltip styles under `~/.config/icewm/themes/Orchis/`. It uses ImageMagick 7, GTK’s symbolic icon encoder and Python GdkPixbuf bindings. Rerun the IceWM generator after changing Flat Remix. In an active IceWM session, press `Super+Shift+R` to reload regenerated files.

### What switches

* **Desktop.** IceWM restarts its window manager when the selected palette changes. i3 reloads its [X resources](.config/i3). Dunst reads the generated `~/.config/dunst/dunstrc.d/50-theme.conf`, including the icon theme and Rofi action menu.
* **GTK and Qt.** The script combines [`base.conf`](.config/xsettingsd/base.conf) with the selected themes in `~/.local/state/theme-switch/xsettingsd.conf` and reloads xsettingsd. IceWM sets GTK window controls on the left. [`.xsessionrc`](.xsessionrc) selects the GTK 3 platform theme for Qt 5 and 6. [`.Xresources`](.Xresources) and xsettingsd specify 105.6 DPI and a 24 px Breeze cursor.
* **Portals.** The [i3](.config/xdg-desktop-portal/i3-portals.conf) and [IceWM](.config/xdg-desktop-portal/icewm-portals.conf) configurations use the GTK portal by default and GNOME Keyring for secrets. The script updates GNOME and XApp color preferences and `~/.config/gtk-4.0/settings.ini`. Some applications need reopening.
* **Editors and terminals.** Neovim, Rofi and tmux read `~/.local/state/theme-switch/mode`. [Alacritty](.config/alacritty/alacritty.toml) imports the generated `~/.local/state/theme-switch/alacritty.toml` link. Alacritty, i3 and Dunst use Gruvbox Light or Kanagawa. The default tmux server reloads its status colors and refreshes its cached background, which can take about 30 seconds.
* **XTerm.** On the first interactive XTerm shell in a light or dark period, [`uxterm-setcolor`](.local/bin/uxterm-setcolor) loads the [XTerm palette](.config/X11) and tmux colors using the clock.

## Wallpaper (BitDay)

Choose the 1920×1080 wallpaper pack on [BitDay’s download page](https://www.bitday.me/download/). Run the following in the download directory, adjusting the archive name if needed. All 12 PNG filenames must match [`schedule.sh`](.config/bitday/schedule.sh).

```sh
mkdir -p ~/Pictures/walls/bitday
unzip -j BitDay-1920x1080.zip '*[0-9][0-9]-*.png' -d ~/Pictures/walls/bitday -x '__MACOSX/*'
```

i3 and IceWM share [`bitday-wallpaper`](.local/bin/bitday-wallpaper). Each ten-minute fade ends at the time listed in the schedule. During fades ImageMagick blends images every 15 seconds. Between fades the service checks the clock at least once a minute and leaves the current image in place. Display changes trigger a redraw with `xwallpaper`. After editing the schedule, run `systemctl --user restart bitday-wallpaper.service`.

On Debian, [`.xsessionrc`](.xsessionrc) adds `--nobg` to `icewm-session` so IceWM leaves the wallpaper to BitDay across restarts and theme changes. If you skip BitDay, configure another wallpaper setter for IceWM.

## Cinnamon

Cinnamon uses its own compositor, session actions and wallpaper player. For [theme switching](#desktop-lightdark-switching) and [clipboard history](#clipboard-history-clipmenu), enable `theme-switch.service`, `theme-switch.timer` and `clipmenud.service` as described in [session services](#session-services).

* **Orchis.** Run [`orchis-cinnamon-fix`](.local/bin/orchis-cinnamon-fix) after installing or updating Orchis or Cinnamon to apply light menu, calendar and power applet colors. [`gtk.css`](.config/gtk-3.0/gtk.css) adds a shadow to Nemo desktop icon labels.
* **Rofi.** Add the [Rofi applet](.local/share/cinnamon/applets/rofi-menu@syedf) in Applets settings. Its Debian logo comes from `desktop-base`. In Keyboard settings, add the custom shortcuts below, replacing `$HOME` with the absolute path to your home directory.

| Shortcut | Command |
| --- | --- |
| Left Super | `$HOME/.local/bin/rofi-launcher -show drun` |
| `Super+Space` | `$HOME/.local/bin/rofi-launcher -show window` |
| `Ctrl+Alt+V` | `$HOME/.local/bin/clipmenu-clip` |

For [BitDay](#wallpaper-bitday), generate the timed wallpaper for your home directory. [`bitday-timed-xml`](.local/bin/bitday-timed-xml) writes absolute image paths through the Stow link into the [tracked XML](.local/share/backgrounds/bitday-timed.xml). Rerun it after changing the schedule or image directory. Pass the image directory as an argument if you use a different location.

```sh
bitday-timed-xml
gsettings set org.cinnamon.desktop.background picture-uri "file://$HOME/.local/share/backgrounds/bitday-timed.xml"
systemctl --user enable --now bitday-resume-watch.service
```

The [resume watcher](.local/bin/bitday-resume-watch) refreshes the slideshow after suspend. Its service runs only in Cinnamon.

## My Neovim cheatsheet

[![Neovim with mini.files, a floating editor, inline Git blame, definition preview and statusline](docs/images/neovim-overview.png)](docs/images/neovim-overview.png)

The leader and local leader are both `,`. Press `,sf` for `<leader>sf`. Mappings are in [init.lua](.config/nvim/init.lua) and [plugins.lua](.config/nvim/lua/plugins.lua).

### Profiles

Use Neovim 0.12 or newer. The [base setup](#link-the-dotfiles) installs the editor. For the full profile, add search, build and Tree-sitter tools. [lazy.nvim](.config/nvim/lua/config/lazy.lua) downloads plugins on first launch.

```sh
sudo apt install ripgrep build-essential curl unzip tree-sitter-cli
nvim
```

Check `:Lazy` for plugin status, `:Mason` for language tools and `:checkhealth` for missing dependencies. Install the runtimes for the languages you use, such as Node.js and npm, a JDK, Go or Python with venv support.

The minimal profile keeps shared settings and skips plugins, language servers and project sessions. Git uses it for commit messages.

| Command | Profile |
| --- | --- |
| `nvim` | Full |
| `NVIM_MINIMAL=1 nvim` or `nvi` | Minimal |
| `svim /etc/some-file` | Minimal through `sudoedit`. This alias expects `~/.local/bin/nvim`. |

The Debian package installs `/usr/bin/nvim`. Adjust the `svim` alias for that path or use `SUDO_EDITOR="env NVIM_MINIMAL=1 /usr/bin/nvim" sudoedit /etc/some-file`.

### Sessions (full profile)

[Sessions](.config/nvim/lua/sessions.lua) are keyed by working directory in `~/.local/share/nvim/sessions/`.

* Bare `nvim` restores the session. `nvim file` and `nvim .` start with the requested files or directory.
* Only the first instance in a directory saves on exit, even when launched with file arguments. The next launch can reclaim a stale PID lock.
* Piped input and launches in `$HOME` skip sessions. Quitting with only unnamed or terminal buffers preserves the previous session.
* **Use `nvi` in unfamiliar checkouts.** Bare `nvim` can execute a local `.nvim/session.vim` if there is no central session with buffers. A bare launch removes the local file even when the central session takes precedence, unless restoration fails.

### Color schemes

The full profile uses Nord on macOS. Elsewhere [`theme.lua`](.config/nvim/lua/theme.lua) watches the [desktop mode file](#desktop-lightdark-switching) and applies `kanagawa-wave` in dark mode or `gruvbox` in light mode. Without a mode file, startup uses dark from 18:00 to 06:00. Choosing a different scheme with `:colorscheme` suspends automatic changes. The minimal profile uses the built-in `default` scheme with a transparent background. It watches the mode file only when a valid mode exists at startup.

### Automatic behaviors

* Both profiles enable persistent undo, relative line numbers, smart-case search and a brief highlight on yank. Files reopen at the last cursor position except in commit and rebase buffers.
* Outside macOS, holding a Visual selection still for 200 ms copies it to the `*` register (PRIMARY on X11).
* The full profile starts with Tree-sitter folds open. When the language server supports it, pausing on a symbol highlights its references until the cursor moves.

### Editor and windows

| Key | Mode | Action |
| --- | --- | --- |
| `<Esc>` | Normal | Clears search highlighting. |
| `<C-h>` / `<C-j>` / `<C-k>` / `<C-l>` | Normal | Focus the window to the left, below, above or right. |
| `<leader>c` | Normal | Toggle the Tree-sitter context threshold between 1 and 18 lines in the full profile. |

### Buffers and files

| Key | Normal mode |
| --- | --- |
| `<leader>bd` | Close the other buffers. |
| `<leader>yp` | Copy the path relative to the working directory to CLIPBOARD. |
| `<leader><Tab>` / `<S-Tab>` | Cycle forward or backward through file buffers in the full profile. |
| `<leader>l` | Switch to the last file buffer in the full profile. |
| `<leader>E` | Toggle `mini.files` at the current file’s directory or the working directory for an unnamed buffer (full profile). |

[Buffer cycling](.config/nvim/lua/bufferpreview.lua) skips files visible in other windows of the same tab, unnamed buffers, terminals and plugin URIs. The floating preview closes after 500 ms.

| Inside `mini.files` | Open the entry in |
| --- | --- |
| `<C-x>` / `<C-v>` | A horizontal or vertical split |
| `<C-t>` | A new tab |
| `<C-f>` | A centered floating window, closing the explorer |

### Terminal

The two [terminal toggles](.config/nvim/lua/term.lua) share a shell. Hiding its window keeps the terminal job running.

| Key | Mode | Action |
| --- | --- | --- |
| `<Esc><Esc>` | Terminal | Exit terminal mode and return to Normal mode. |
| `<leader>tv` | Normal | Toggle the shared terminal in a vertical split (full profile). |
| `<leader>tf` | Normal | Toggle the shared terminal in a centered float (full profile). |

### Search (Telescope, full profile)

| Key | Normal mode |
| --- | --- |
| `<leader>sf` | Find files, including hidden files. Excludes `.git/` and respects `.gitignore` with ripgrep. |
| `<leader>sg` | Live grep in the working directory. |
| `<leader>sw` | Search for the current word under the cursor. |
| `<leader>s/` | Live grep in open files. |
| `<leader>sp` | Live grep in a directory. Leave the prompt blank or enter `%` for the current file’s directory. |
| `<leader>/` | Fuzzily search within the current buffer. |
| `<leader>sh` | Search help tags. |
| `<leader>sk` | Search keymaps. |
| `<leader>sd` | Search diagnostics. |
| `<leader>ss` | List Telescope pickers. |
| `<leader>sr` | Resume the last Telescope search. |
| `<leader>s.` | List recent files. |
| `<leader>sn` | Search Neovim config files. |
| `<leader><leader>` | Find existing buffers. In the picker, `<C-d>` (insert mode) or `dd` (normal mode) deletes the selected buffer. |

In file pickers, `<C-x>`, `<C-v>` and `<C-t>` open a horizontal split, vertical split or tab. `<C-f>` opens a [centered float](.config/nvim/lua/floatwin.lua) or uses the default action for entries without a file path.

### Comments and surrounding pairs (full profile)

| Key | Mode | Action |
| --- | --- | --- |
| `gcc` | Normal | Toggle comments on the current line. |
| `gc` | Normal / Visual | Comment or uncomment a motion or selection. `gcip` targets the paragraph. |
| `sa{motion}{char}` | Normal | Add a surrounding pair. `saiw"` quotes the word under the cursor. |
| `sa{char}` | Visual | Surround the selection. |
| `sd{char}` | Normal | Delete a surrounding pair. |
| `sr{from}{to}` | Normal | Replace a surrounding pair. |

### Language servers (full profile)

[Mason](.config/nvim/lua/plugins.lua) installs servers for Clojure, Python, TypeScript, Lua, Go, Java, Astro, CSS and Tailwind CSS. The TypeScript server handles TypeScript and TSX. Astro uses the TypeScript SDK bundled with Mason’s TypeScript language server. Flow runs separately via `npx --no-install flow lsp` and needs a local installation.

These mappings become available when a server attaches to a buffer.

| Key | Mode | Action |
| --- | --- | --- |
| `grn` | Normal | Rename the symbol under the cursor. |
| `gra` | Normal / Visual | Trigger a code action. |
| `grr` | Normal | Go to references (via Telescope). |
| `gri` | Normal | Go to implementation (via Telescope). |
| `grd` | Normal | Go to definition (via Telescope). |
| `grv` | Normal | Go to definition in a vertical split. |
| `grx` | Normal | Go to definition in a horizontal split. |
| `grp` | Normal | Peek the definition in a small float at the cursor. Leaving the float closes it. |
| `grD` | Normal | Go to declaration. |
| `grt` | Normal | Go to type definition (via Telescope). |
| `gO` | Normal | Show document symbols (via Telescope). |
| `gW` | Normal | Show workspace symbols (via Telescope). |

### Diagnostics

| Key | Mode | Action |
| --- | --- | --- |
| `[d` | Normal | Go to the previous diagnostic message. |
| `]d` | Normal | Go to the next diagnostic message. |
| `<leader>e` | Normal | Show diagnostics in a floating window. |
| `<leader>q` | Normal | Open diagnostics in the location list. |

### Autocompletion (full profile)

`blink.cmp` uses the `super-tab` preset, LuaSnip and completion sources for LSP, paths, snippets and LazyDev. Documentation opens automatically after 500 ms.

| Key | Mode | Action |
| --- | --- | --- |
| `<Tab>` | Insert | Accept a completion or advance to the next snippet placeholder. |
| `<S-Tab>` | Insert | If a snippet is active, move to the previous placeholder. |
| `<C-Space>` | Insert | Open completion or toggle documentation. |
| `<C-e>` | Insert | Cancel completion. |
| `<C-n>` / `<Down>` | Insert | Select the next item in the menu. |
| `<C-p>` / `<Up>` | Insert | Select the previous item in the menu. |
| `<C-b>` / `<C-f>` | Insert | Scroll documentation up or down. |
| `<C-k>` | Insert | Toggle signature help window. |

### AI suggestions (full profile)

[Inline suggestions](.config/nvim/lua/autocomplete.lua) start **off**. When enabled, a 400 ms typing pause sends the current line and up to 60 lines above and 20 lines below it to the selected backend. The Claude prompt also includes the filename and language. Keep suggestions off in buffers containing sensitive data.

| Backend | Configured model | Requirement |
| --- | --- | --- |
| `deepseek` (default) | `deepseek-v4-flash` | `~/.config/llm/secrets/deepseek` |
| `mistral` | `codestral-2508` | `~/.config/llm/secrets/mistral-free` |
| `qwen` | `qwen/qwen3-coder` via OpenRouter | `~/.config/llm/secrets/openrouter` |
| `claude` | `haiku` | Authenticated `claude` CLI on `PATH` |

HTTP backends use `curl`. At startup, a missing DeepSeek key file selects the Claude CLI if available. If neither is available, the completion commands and mappings are skipped. To start with another backend, change `backend` in `lua/autocomplete.lua`.

* `<leader>ta` or `:ClaudeCompleteToggle` toggles suggestions. `:ClaudeCompleteBackend mistral` switches the active backend for this instance.
* Press `<C-l>` in Insert mode to accept. Typing, moving the cursor or leaving Insert mode dismisses the suggestion.

### AI selection transform (full profile)

[Selection transforms](.config/nvim/lua/transform.lua) are independent of the completion toggle. The mapping requires `curl` and a readable `~/.config/llm/secrets/openrouter` at startup.

Select text in Visual mode and press `<leader>ai`. Enter an instruction and press `Enter` to submit or `Esc` to cancel. The request sends the filename, language, instruction, **entire selected lines** and up to 48,000 bytes of surrounding text to OpenRouter. The configured model is `openai/gpt-5.6-luna`. A changed buffer invalidates the response. Press `u` to undo an applied edit.

### Formatting (`conform.nvim`, full profile)

`<leader>f` formats the buffer or Visual selection. Install `prettierd` or `prettier` and `shfmt` separately for the file types below. Save-time formatting has a one-second timeout and skips C, C++ and Java. Both paths fall back to the language server when no configured formatter is available. Check `:ConformInfo` for the active formatter.

| File type | Formatter |
| --- | --- |
| Lua | `stylua` via Mason |
| Java (manual) | `palantir-java-format` via Mason |
| JavaScript, JSX, TypeScript, TSX, JSON, Astro | First available of `prettierd` and `prettier` |
| Shell (`sh`) | `shfmt` |

### Git (full profile)

`gitsigns.nvim` shows blame at the end of the current line after one second.

| Command or key | Mode | Action |
| --- | --- | --- |
| `<leader>gb` | Normal | Show a detailed git blame popup for the current line. |
| `<leader>gd` | Normal | Preview the current git hunk in a floating window. |
| `:Gitsigns toggle_current_line_blame` | Command | Toggle the git blame annotation for the current line. |
| `:Gitsigns nav_hunk next` / `:Gitsigns nav_hunk prev` | Command | Jump between hunks. |

### Java

In a Java buffer, [`<leader>r`](.config/nvim/after/ftplugin/java.lua) saves the file and runs it in a terminal split. Neovim runs the nearest `run` file at or above the file’s directory with the source path as its argument. The script must be executable. If none exists, it runs `java File.java`.

### Other plugins (full profile)

* `guess-indent.nvim` detects indentation. `mini.indentscope` draws scope guides and `mini.trailspace` highlights trailing spaces. Use `:lua MiniTrailspace.trim()` to remove them.
* `mini.clue` shows prefix hints and `mini.statusline` shows the cursor position. `mini.git` provides `:Git`.
* `fidget.nvim` shows LSP progress. `hardtime.nvim` prompts for more efficient motions. `smear-cursor.nvim` animates the cursor and `nvim-colorizer.lua` previews colors.

## My tmux cheatsheet

The main [tmux config](.config/tmux/tmux.conf) uses **`Ctrl+a`** as its prefix. Press it twice to send a literal `Ctrl+a`. `Ctrl+b` is unbound.

Interactive Bash runs `exec tmux` when `TERM` is `alacritty` or `xterm-256color`, unless `TMUX` is set, `TERM_PROGRAM` is `vscode` or `NOTMUX=true`. Run `NOTMUX=true alacritty` to open a plain shell. Alternatively, `touch /tmp/.notmux` sets the flag for the next interactive Bash process that reads this config and consumes the file.

### Keybindings

Press the prefix, release it, then press the key. The split and floating pane bindings inherit the current pane’s working directory.

| After `Ctrl+a` | Action |
| --- | --- |
| `\|` | Split side by side. |
| `-` | Split above and below. |
| `H` / `J` / `K` / `L` | Focus the pane to the left, below, above or right. |
| `l` (lowercase L) | Return to the last window. |
| `P` | Open a centered floating pane at 60% of the window width and height. Requires a tmux build with `new-pane`, such as 3.8. |
| `[` | Enter vi copy mode. Press `Space` to select, `y` to copy and keep the selection, `Enter` to copy and exit or `q` to quit. |

### Status and theme

Mouse selection, resizing and scrolling are enabled. The status bar is at the top with the session name, windows, pane title, battery and clock. [`battery`](.config/tmux/battery) prints a Nerd Font icon for the charge level, followed by a lightning bolt when plugged in and red at 10% or below when discharging. It prints nothing without a battery. One line is active by default. To show the configured pane sizes and active pane on a second line, add `set -g status 2` to `~/.tmux.local.conf`.

* The terminal title shows the pane title, window name and session name. Escape time is 5 ms. Extended keys use CSI u encoding and terminal escape passthrough is enabled.
* [`tmux.dark.conf`](.config/tmux/tmux.dark.conf) and [`tmux.light.conf`](.config/tmux/tmux.light.conf) set the window colors. Startup reads the [desktop mode](#desktop-lightdark-switching) or falls back to the clock. `theme-switch` reloads colors in the default server.
* The `tmuxt2` Bash alias uses an independent server on the `syed-f2` socket with [`tmux.2.conf`](.config/tmux/tmux.2.conf) and prefix `Ctrl+Space`. It has its own status style.
* [`tmux.default.conf`](.config/tmux/tmux.default.conf) is a standalone reference.

### Machine-local overrides

The main config loads `~/.tmux.local.conf` last if present. Put machine-specific overrides there. If you have TPM installed at `~/.tmux/plugins/tpm`, keep its `run` command last.

```tmux
set -g @plugin 'tmux-plugins/tpm'
set -g @plugin 'tmux-plugins/tmux-sensible'
set -g @plugin 'nordtheme/tmux'
run '~/.tmux/plugins/tpm/tpm'
```

Reload the main config in a running server with `tmux source-file ~/.config/tmux/tmux.conf`.
