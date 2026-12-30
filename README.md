# Syed's Dotfiles

Debian testing on X11, with **i3** for tiling and **IceWM** for floating windows.

## Contents

- **Cheatsheets**
  - [Neovim](#neovim-cheatsheet)
  - [tmux](#tmux-cheatsheet)
  - [Bash and Git](#bash-and-git)
  - [Desktop shortcuts for both sessions](#desktop-shortcuts)
  - [i3](#i3-cheatsheet)
  - [IceWM](#icewm-cheatsheet)
  - [Clipboard history](#clipboard-history)
- **Setup**
  - [Link the dotfiles](#link-the-dotfiles)
  - [Set up Neovim](#set-up-neovim)
  - [Install desktop packages and fonts](#desktop-packages-and-fonts)
  - [Install themes](#themes)
  - [Choose optional desktop features](#optional-desktop-features)
  - [Enable services and check the session](#session-services)
  - [Apply system settings](#system-files)

## Neovim cheatsheet

In [Neovim](.config/nvim/init.lua), the leader key is **`,`**. Type `,sf` to find files. `<C-x>` means Ctrl+x and `<S-Tab>` means Shift+Tab.

These shortcuts assume `nvim` with the [full profile](#set-up-neovim). **Use `nvi` in unfamiliar checkouts.** Bare `nvim` can run and remove a project's `.nvim/session.vim`.

<details>
<summary>Show the Neovim layout</summary>

[![Neovim with mini.files, a floating editor, inline Git blame, definition preview and statusline](docs/images/neovim-overview.png)](docs/images/neovim-overview.png)

</details>

### Find files and search text

Use [Telescope](.config/nvim/lua/plugins.lua) to search from Normal mode.

| Key | Normal mode |
| --- | --- |
| `,sf` | Find files, including hidden files. Excludes `.git/` and respects `.gitignore` with ripgrep. |
| `,sg` | Live grep in the working directory. |
| `,sw` | Search for the current word under the cursor. |
| `,s/` | Live grep in open files. |
| `,sp` | Live grep in a directory. Leave the prompt blank or enter `%` for the current file’s directory. |
| `,/` | Fuzzily search within the current buffer. |
| `,sh` | Search help tags. |
| `,sk` | Search keymaps. |
| `,sd` | Search diagnostics. |
| `,ss` | List Telescope pickers. |
| `,sr` | Resume the last Telescope search. |
| `,s.` | List recent files. |
| `,sn` | Search Neovim config files. |
| `,,` | Find open buffers. Delete the selected buffer with `<C-d>` in Insert mode or `dd` in Normal mode. |

### Buffers and windows

| Key | Normal mode |
| --- | --- |
| `,bd` | Close the other buffers. |
| `,yp` | Copy the path relative to the working directory to CLIPBOARD. |
| `,<Tab>` / `<S-Tab>` | Cycle forward or backward through file buffers. |
| `,l` | Switch to the last file buffer. |
| `,E` | Toggle `mini.files` in the current file’s directory, or the working directory for an unnamed buffer. |
| `<C-h>` / `<C-j>` / `<C-k>` / `<C-l>` | Focus the window to the left, below, above or right. |
| `<Esc>` | Clear search highlighting. |
| `,c` | Switch the Tree-sitter context limit between 1 and 18 lines. |

[Buffer cycling](.config/nvim/lua/bufferpreview.lua) skips files visible in other windows of this tab, unnamed buffers, terminals and plugin buffers.

| In Telescope file pickers or `mini.files` | Open the file in |
| --- | --- |
| `<C-x>` / `<C-v>` | A horizontal or vertical split |
| `<C-t>` | A new tab |
| `<C-f>` | A [centered floating window](.config/nvim/lua/floatwin.lua) |

### Terminal

| Key | Mode | Action |
| --- | --- | --- |
| `<Esc><Esc>` | Terminal | Exit terminal mode and return to Normal mode. |
| `,tv` | Normal | Toggle the shared terminal in a vertical split. |
| `,tf` | Normal | Toggle the shared terminal in a centered float. |

Both [terminal views](.config/nvim/lua/term.lua) share one shell. Hiding it keeps the job running.

### Comments and surrounding pairs

| Key | Mode | Action |
| --- | --- | --- |
| `gcc` | Normal | Toggle comments on the current line. |
| `gc` | Normal / Visual | Comment or uncomment a motion or selection. `gcip` targets the paragraph. |
| `sa{motion}{char}` | Normal | Add a surrounding pair. `saiw"` quotes the word under the cursor. |
| `sa{char}` | Visual | Surround the selection. |
| `sd{char}` | Normal | Delete a surrounding pair. |
| `sr{from}{to}` | Normal | Replace a surrounding pair. |

### Language servers

These keys work once a language server attaches to the buffer.

| Key | Normal mode |
| --- | --- |
| `grn` | Rename the symbol under the cursor. |
| `gra` | Trigger a code action. Also works in Visual mode. |
| `grr` | Go to references. |
| `gri` | Go to implementation. |
| `grd` | Go to definition. |
| `grv` | Go to definition in a vertical split. |
| `grx` | Go to definition in a horizontal split. |
| `grp` | Peek the definition in a small float at the cursor. Leaving the float closes it. |
| `grD` | Go to declaration. |
| `grt` | Go to type definition. |
| `gO` | Show document symbols. |
| `gW` | Show workspace symbols. |

### Diagnostics

| Key | Normal mode |
| --- | --- |
| `[d` | Go to the previous diagnostic message. |
| `]d` | Go to the next diagnostic message. |
| `,e` | Show diagnostics in a floating window. |
| `,q` | Open diagnostics in the location list. |

### Completion and snippets

| Key | Insert mode |
| --- | --- |
| `<Tab>` | Accept a completion or advance to the next snippet placeholder. |
| `<S-Tab>` | If a snippet is active, move to the previous placeholder. |
| `<C-Space>` | Open completion or toggle documentation. |
| `<C-e>` | Cancel completion. |
| `<C-n>` / `<Down>` | Select the next item in the menu. |
| `<C-p>` / `<Up>` | Select the previous item in the menu. |
| `<C-b>` / `<C-f>` | Scroll documentation up or down. |
| `<C-k>` | Toggle signature help window. |

### Formatting and Java

- `,f` formats the buffer or Visual selection. `:ConformInfo` shows the active formatter.
- Formatting on save skips C, C++ and Java and times out after one second.
- In Java, [`,r`](.config/nvim/after/ftplugin/java.lua) saves and runs the file in a terminal split. The nearest `run` script in the file's directory or a parent must be executable. Without a script, Neovim runs `java File.java`.

### Git changes

| Command or key | Mode | Action |
| --- | --- | --- |
| `,gb` | Normal | Show a detailed git blame popup for the current line. |
| `,gd` | Normal | Preview the current git hunk in a floating window. |
| `:Gitsigns toggle_current_line_blame` | Command | Toggle the git blame annotation for the current line. |
| `:Gitsigns nav_hunk next` / `:Gitsigns nav_hunk prev` | Command | Jump between hunks. |

### AI suggestions and edits

[Inline suggestions](.config/nvim/lua/autocomplete.lua) start **off**. [Selection edits](.config/nvim/lua/transform.lua) work independently. Both require [backend setup](#ai-backends). Avoid using either with sensitive text.

| Key or command | Action |
| --- | --- |
| `,ta` or `:ClaudeCompleteToggle` | Toggle inline suggestions. |
| `:ClaudeCompleteBackend mistral` | Switch backend for this instance. |
| `<C-l>` in Insert mode | Accept a suggestion. Move or keep typing to dismiss it. |
| `,ai` in Visual mode | Enter an instruction. Press `Enter` to submit or `Esc` to cancel. Undo with `u`. |

**What leaves the editor**

- After a 400 ms pause, suggestions send the current line and up to 60 lines above and 20 below. Claude also gets the filename and language.
- Selection edits send OpenRouter **entire selected lines**, up to 48,000 bytes of surrounding text, the filename, language and instruction.

[Back to contents](#contents)

## tmux cheatsheet

Press **`Ctrl+a`**, release it, then press the next key. Press `Ctrl+a` twice to send a literal `Ctrl+a`.

| After `Ctrl+a` | Action |
| --- | --- |
| `\|` | Split side by side. |
| `-` | Split above and below. |
| `H` / `J` / `K` / `L` | Focus the pane to the left, below, above or right. |
| `l` (lowercase L) | Return to the last window. |
| `P` | Open a floating pane. Requires tmux with `new-pane` support. |
| `[` | Enter vi copy mode. |

In copy mode, press `Space` to start selecting. Press `y` to copy and keep the selection, `Enter` to copy and exit, or `q` to quit.

- New splits and floating panes start in the current pane’s directory. The mouse supports selection, resizing and scrolling.
- Put overrides in `~/.tmux.local.conf`. For pane sizes on a second status line, add `set -g status 2`.
- Reload the [main config](.config/tmux/tmux.conf) with `tmux source-file ~/.config/tmux/tmux.conf`.

## Bash and Git

[Interactive Bash](.bashrc) uses vi editing, fzf and [Starship](.config/starship.toml). It starts tmux automatically in Alacritty and `xterm-256color` shells outside VS Code and existing tmux sessions.

| Command | Action |
| --- | --- |
| `xcopy` | Copy standard input to the X11 clipboard. |
| `NOTMUX=true alacritty` | Open a terminal without tmux. |
| `tmuxt2` | Start a [second tmux server](.config/tmux/tmux.2.conf) on socket `syed-f2` with prefix `Ctrl+Space`. |
| `nvi` | Open minimal Neovim without plugins or project sessions. |
| `svim FILE` | Use minimal Neovim through `sudoedit`. [Check the editor path first](#set-up-neovim). |
| `xt80x24`, `xt80x43`, `xt132x43` | Resize the active window to a preset pixel size. |
| `n` / `N` in delta | Jump to the next or previous diff section. |

Git uses minimal Neovim for commits and `zdiff3` conflict markers. Add local Bash aliases to `~/.bash_aliases`.

## Desktop shortcuts

**Super** is the Windows key. These shortcuts work in both i3 and IceWM.

| Shortcut | Action |
| --- | --- |
| `Super+Enter` | Alacritty. Use `Alt+Enter` to toggle fullscreen. |
| `Super+D` | Applications. Press again to close. |
| `Super+Space` | Switch between open windows. |
| `Ctrl+Alt+V` | [Clipboard history](#clipboard-history) |
| `Super+Shift+T` | [Tray menus](.local/bin/rofi-tray) |
| `Super+Shift+N` | [Wi-Fi](.local/bin/rofi-wifi) |
| `Super+Shift+B` | [Bluetooth](.local/bin/rofi-bluetooth) |
| `Super+F` | Toggle fullscreen for the focused window. |
| `Super+Shift+Q` | Close the focused window. |
| `Super+Shift+R` | Restart the window manager. |
| `Super+Shift+E` | Log out after confirmation. |
| `AltGr+4` | Type ₹ using Right Alt. |

### Rofi menus

- **Session actions** — Press `Super+D` and search for **Lock Screen**, **Log Out**, **Restart** or **Shut Down**. **Restart reboots the computer.**
- **Wi-Fi** — Select a network to connect or disconnect. Use **More settings** for hidden or enterprise networks.
- **Bluetooth** — Select a paired device to toggle its connection or choose **Scan for new devices** to pair one.
- **Tray** — Search for **Open** or a submenu action. XEmbed-only icons have no Rofi menu.

### Notifications

| Shortcut or mouse button | Action |
| --- | --- |
| `Super+n` / right click | Close the newest notification or the one clicked. |
| `Super+Ctrl+n` / middle click | Close all. |
| `Super+grave` | Recall the last notification from history. |
| `Super+Shift+grave` | Show actions for the newest notification in Rofi. |
| Left click | Run the default action and close the notification. |

### Screenshots and hardware keys

| Key | Action |
| --- | --- |
| `Print Screen` or `Super+Shift+S` | Save the whole screen. |
| `Ctrl+Print Screen` or `Ctrl+Super+Shift+S` | Drag to select an area. Release to save or press `Esc` to cancel. |
| Calculator | Open MATE Calculator. |
| Volume / brightness | Adjust by 5%. Raising volume unmutes the output. |
| Speaker / mic mute | Toggle output or input independently. |
| Play / Pause / Next / Previous | Control the first player listed by `playerctl`. |

[Flameshot](.config/flameshot/flameshot.ini) saves PNGs in `Screenshots` under the XDG Pictures directory. [Install the apps](#default-applications) to enable screenshots and the calculator.

### Locking and battery

- Run `loginctl lock-session` to lock immediately. Both sessions lock on suspend or after 15 minutes idle. The screen powers down after 16 minutes.
- A persistent keyboard or pointer grab can delay locking beyond the sleep inhibitor timeout. Without a cached BitDay image, the lock screen uses a solid background.
- [Optional idle suspend](.local/bin/battery-idle-suspend) runs after an hour idle only when the system battery is discharging and external power is offline.
- Check `upower -d` for the critical battery action. **This laptop powers off at the action threshold.** Save work before then.

## i3 cheatsheet

Hold `Super` to reveal the bar. Hold it while dragging to move a floating window. Click the clock to open the calendar.

| Shortcut | Action |
| --- | --- |
| `Super+h/j/k/l` or `Super+Arrow` | Focus left, down, up or right. Add `Shift` to move the window. |
| `Super+Tab` | Return to the previous window on this workspace, including floating windows. |
| `Super+a` | Focus the parent container. |
| `Super+b` / `Super+v` | Set the next split to horizontal or vertical. |
| `Super+s` / `Super+w` / `Super+e` | Stack, use tabs or toggle the split direction. |
| `Super+Shift+Space` / `Super+t` | Toggle floating or switch focus between tiled and floating windows. |
| `Super+1` through `Super+0` | Switch to workspaces 1 through 10. Add `Shift` to send the window there. |
| `Super+Shift+Minus` / `Super+Minus` | Move to the scratchpad or show a scratchpad window. |
| `Super+r` | Resize using `h/j/k/l` or arrows. Exit with `Enter`, `Esc` or `Super+r`. |
| `Super+c` | Toggle the calendar. |
| `Super+Shift+c` | Reload the [i3 config](.config/i3/config). |

## IceWM cheatsheet

Move the pointer to the bottom edge to reveal the panel. Click the clock for a calendar, scroll over workspace numbers to switch, or click the far-right strip to show the desktop.

| Shortcut | Action |
| --- | --- |
| `Super+A` | Open the [IceWM menu](.config/icewm/menu). |
| `Super+L` | Lock the screen. In i3 this key focuses right. |
| `Super+Tab` | Return to the previous window. Hold Super and repeat Tab to cycle, adding Shift to reverse. |
| `Ctrl+Alt+Esc` | Open IceWM’s window list. |
| `Super+1` through `Super+4` | Switch workspaces. Add Shift to bring the window along. |
| `Super+Left` / `Super+Right` | Tile left or right. |
| `Super+Up` / `Super+Down` | Maximize or restore. |
| `Super` + left drag | Move the window. |
| `Super` + right drag | Resize near a corner. |
| `Alt+F8` | Resize with arrows and press `Enter` to finish. |
| `Alt+F4` | Close the window. |

To resize by dragging, grab just outside an IceWM frame or just inside a GTK header-bar window. Keep Picom and `Alpha=1` enabled for the invisible resize border.

## Clipboard history

Press **`Ctrl+Alt+V`** to open [clipmenu](#install-clipmenu). It records explicit text copies such as `Ctrl+C` or Neovim’s `"+y`. Selecting text for middle-click paste uses PRIMARY and skips history.

**History survives reboots in plaintext, including passwords.** Before copying sensitive text, run `clipctl disable`. When finished, run `xsel --clipboard --clear` before `clipctl enable`.

| In the menu | Effect |
| --- | --- |
| `Enter` | Copy the selected text to CLIPBOARD for pasting. |
| `Esc` | Close the menu without selecting a copy. |
| `Shift+Delete` | Delete the highlighted entry and reopen at the same row. |
| `Ctrl+Shift+Delete` | Open the clearing menu with **Cancel** selected. |
| **Clear history and clipboard** | Clear the active CLIPBOARD selection, then delete the history. |
| **Clear history only** | Keep the current copy available. It can return to history when `clipmenud` restarts. |

Check recording with `clipctl status` and locate saved entries with `clipctl cache-dir`. Clearing history leaves PRIMARY and copies held by other applications intact.

[Back to contents](#contents)

## Link the dotfiles

GNU Stow links this checkout into your home directory. The clone command assumes GitHub SSH access. Create the writable directories first to keep generated files and installed binaries outside the checkout.

```sh
sudo apt install git stow tmux fzf starship git-delta xclip wmctrl xdotool neovim
git clone git@github.com:furquan-lp/dotfiles.git ~/dotfiles
mkdir -p ~/.local/bin ~/.local/lib ~/.local/share/applications \
  ~/.config/systemd/user ~/.config/gtk-3.0 ~/.config/autostart \
  ~/.config/dunst ~/.config/nvim ~/.config/icewm
cd ~/dotfiles
stow --simulate --verbose .
```

Check the Stow preview for conflicts before linking.

- Back up conflicting files, especially `~/.bashrc` and `~/.gitconfig`.
- Check the Git identity and credential username in [`.gitconfig`](.gitconfig) and `PNPM_HOME` in [`.bashrc`](.bashrc).
- Check for untracked files. Stow can link them too. The [ignore list](.stow-local-ignore) excludes `docs/` and `etc/`.

```sh
cd ~/dotfiles
stow .
```

Open a new terminal to load the aliases and `~/.local/bin`. Repeat the preview and linking steps when a pull adds files.

## Set up Neovim

Use Neovim **0.12 or newer**. For the full profile, install the search and build tools, then launch Neovim to let [lazy.nvim](.config/nvim/lua/config/lazy.lua) download plugins.

```sh
sudo apt install ripgrep build-essential curl unzip tree-sitter-cli
nvim
```

| Command | Check |
| --- | --- |
| `:Lazy` | Plugin installation |
| `:Mason` | Language servers and formatters |
| `:checkhealth` | Missing dependencies |

Install the runtimes your projects need, such as Node.js and npm, a JDK, Go or Python with venv support. Flow needs a local installation for `npx --no-install flow lsp`.

### Minimal profile

`NVIM_MINIMAL=1 nvim` (alias `nvi`) skips plugins, language servers and sessions. Both profiles support window navigation, `,bd`, `,yp`, diagnostics and `<Esc><Esc>` in terminals.

The `svim` alias expects `~/.local/bin/nvim`. For Debian's `/usr/bin/nvim`, edit the alias or use this command.

```sh
SUDO_EDITOR="env NVIM_MINIMAL=1 /usr/bin/nvim" sudoedit /etc/some-file
```

### Project sessions

[Sessions](.config/nvim/lua/sessions.lua) live in `~/.local/share/nvim/sessions/`, grouped by working directory.

- `nvim` restores the session. `nvim file` and `nvim .` open the requested path instead.
- Only the first instance in a directory saves on exit, even if launched with file arguments.
- Piped input and launches in `$HOME` skip sessions. Quitting with only terminal or unnamed buffers preserves the previous session.
- **Use `nvi` in untrusted projects.** Bare `nvim` can source `.nvim/session.vim` when the central session has no buffers. It removes the local file even if Neovim restores the central session, unless restoration fails.

### Formatters

Install Prettier or prettierd and shfmt separately. Conform falls back to the language server when no configured formatter is available.

| File type | Formatter |
| --- | --- |
| Lua | `stylua` via Mason |
| Java (manual) | `palantir-java-format` via Mason |
| JavaScript, JSX, TypeScript, TSX, JSON, Astro | First available of `prettierd` and `prettier` |
| Shell (`sh`) | `shfmt` |

### AI backends

| Backend | Configured model | Requirement |
| --- | --- | --- |
| `deepseek` (default) | `deepseek-v4-flash` | `~/.config/llm/secrets/deepseek` |
| `mistral` | `codestral-2508` | `~/.config/llm/secrets/mistral-free` |
| `qwen` | `qwen/qwen3-coder` via OpenRouter | `~/.config/llm/secrets/openrouter` |
| `claude` | `haiku` | Authenticated `claude` CLI on `PATH` |

HTTP backends require `curl`. If the DeepSeek key is missing, suggestions fall back to the Claude CLI. Without either, Neovim skips the suggestion commands. To choose another default, edit `backend` in [autocomplete.lua](.config/nvim/lua/autocomplete.lua).

Selection edits require `curl` and a readable OpenRouter key at startup. Review [what gets sent](#ai-suggestions-and-edits) before using either feature.

## Desktop packages and fonts

Start with a working X11 login through LightDM, a systemd user session and PipeWire with `pipewire-pulse` or PulseAudio. [Link the dotfiles](#link-the-dotfiles) first.

### Shared packages

```sh
sudo apt install i3lock dex snixembed xss-lock picom xwallpaper imagemagick \
  xsettingsd xdg-desktop-portal xdg-desktop-portal-gtk gnome-keyring mate-polkit \
  xautolock upower poweralertd brightnessctl playerctl dunst pulseaudio-utils util-linux \
  network-manager network-manager-applet nm-connection-editor python3-gi gir1.2-glib-2.0 \
  gir1.2-nm-1.0 bluez blueman rofi alacritty xsel cinnamon-settings-daemon \
  gsettings-desktop-schemas dbus-bin libglib2.0-bin x11-utils x11-xserver-utils \
  x11-xkb-utils procps psmisc \
  fonts-noto-core fontconfig breeze-cursor-theme qt5-gtk-platformtheme qt6-gtk-platformtheme \
  xdg-utils unzip
```

### Window manager

Install either or both. IceWM uses `i3lock` and runs independently of i3.

```sh
# i3
sudo apt install i3-wm i3status gsimplecal

# IceWM
sudo apt install --no-install-recommends icewm libgtk-3-bin nemo engrampa gir1.2-gtk-3.0 \
  gir1.2-gdkpixbuf-2.0 librsvg2-common
```

For IceWM, check the [Firefox toolbar shortcut](.config/icewm/toolbar). It runs `gtk-launch firefox` and needs `firefox.desktop`. If you have `firefox-esr.desktop`, change the last argument to `firefox-esr`.

### Fonts

Download [DroidSansMono Nerd Fonts](https://www.nerdfonts.com/font-downloads). Install these files in `~/.local/share/fonts/` and run `fc-cache -f`.

- `DroidSansMNerdFont-Regular.otf` for Alacritty
- `DroidSansMNerdFontPropo-Regular.otf` for i3bar icons

## Themes

Install [Orchis](https://github.com/vinceliuice/Orchis-theme) under `~/.themes/` and [Flat Remix](https://github.com/daniruiz/flat-remix) under `~/.local/share/icons/`. The scripts expect these directory names.

| Resource | Light | Dark |
| --- | --- | --- |
| GTK 3 | `Orchis-Compact` | `Orchis-Dark-Compact` |
| GTK 4 CSS source | `Orchis-Light-Compact` | `Orchis-Dark-Compact` |
| Desktop icons | `Flat-Remix-Black-Light` | `Flat-Remix-Grey-Dark` |

IceWM also requires `Flat-Remix-Black-Dark` for menu and toolbar icons.

**Back up `gtk.css`, `gtk-dark.css` and `assets` in `~/.config/gtk-4.0/` first.** Move any real `assets` directory aside so the generator can create its symlink.

Run the generators after installing or updating the assets. The IceWM generator requires ImageMagick 7.

```sh
~/.local/bin/orchis-adw-combine

# IceWM only
~/.local/bin/orchis-icewm
```

### Switch appearance

[Theme switching](.local/bin/theme-switch) runs at login and at 06:00 and 18:00 local time.

| Command | Effect |
| --- | --- |
| `theme-switch light` | Use light mode until the next automatic run. |
| `theme-switch dark` | Use dark mode until the next automatic run. |
| `theme-switch auto` | Apply the scheduled mode immediately. |

- IceWM restarts when the palette changes. After regenerating its theme manually, press `Super+Shift+R`.
- Neovim, Rofi and tmux read `~/.local/state/theme-switch/mode`. Choosing a Neovim `:colorscheme` pauses automatic changes.
- Reopen apps that keep the old theme. The default tmux server can take about 30 seconds to refresh.
- After editing a [Picom profile or shader](.config/picom), run `systemctl --user restart picom.service`.

## Optional desktop features

Skip ahead to [session services](#session-services) if you only need the base desktop.

### Default applications

Install the apps for the screenshot and calculator keys. Review the desktop IDs in [`default-apps`](.local/bin/default-apps) before applying them. The script updates the listed associations in `~/.config/mimeapps.list`.

```sh
sudo apt install qimgv kimageformat6-plugins qt6-image-formats-plugins \
  atril neovim nemo engrampa vlc mate-calc flameshot \
  xdg-user-dirs xdg-utils
default-apps apply
xdg-mime query default image/png
```

### Install clipmenu

Read the [clipboard privacy warning](#clipboard-history) first. Disable other history managers and build [clipmenu](https://github.com/cdown/clipmenu#manual-installation) outside this checkout.

```sh
sudo apt install build-essential libx11-dev libxfixes-dev rofi xsel
mkdir -p ~/src ~/.local/state
git clone https://github.com/cdown/clipmenu.git ~/src/clipmenu
make -C ~/src/clipmenu PREFIX="$HOME/.local" install
```

Enable `clipmenud.service` below. The separate `csd-clipboard.service` keeps clipboard contents available after an application closes.

### BitDay wallpaper

Download the 1920×1080 pack from [BitDay](https://www.bitday.me/download/). In the download directory, adjust the archive name if needed and extract the images.

```sh
mkdir -p ~/Pictures/walls/bitday
unzip -j BitDay-1920x1080.zip '*[0-9][0-9]-*.png' -d ~/Pictures/walls/bitday -x '__MACOSX/*'
```

All 12 filenames must match [the schedule](.config/bitday/schedule.sh). Each ten-minute fade ends at the listed time. After edits, run `systemctl --user restart bitday-wallpaper.service`.

If you skip BitDay, choose another wallpaper setter for IceWM. [`.xsessionrc`](.xsessionrc) disables IceWM’s built-in background.

## Session services

Run these commands as the desktop user. Omit the i3 units for an IceWM-only setup and enable only the optional services you want.

```sh
systemctl --user daemon-reload
systemctl --user enable theme-switch.service theme-switch.timer picom.service \
  xsettingsd.service snixembed.service csd-clipboard.service

# i3 only
systemctl --user enable i3-focus-last.service i3-nm-applet.service

# Optional services
systemctl --user enable bitday-wallpaper.service
systemctl --user enable clipmenud.service
systemctl --user enable battery-idle-suspend.service
```

Log out and select **i3** or **IceWM Session** in LightDM. Log out before switching desktops because both use the same systemd user manager and D-Bus session bus.

### Check the installation

Run these checks in Bash after login. Expect active services and one `xss-lock` sleep inhibitor for the session.

```bash
systemctl --user is-active "${XDG_CURRENT_DESKTOP,,}-session.target" wm-session.target \
  picom.service snixembed.service "i3-lock@$XDG_SESSION_ID.service"
systemctl --user --failed
systemd-inhibit --list
journalctl --user -b -u theme-switch -u picom -u snixembed
```

For i3, also check the config and the services for window switching and network authentication.

```sh
i3 -C -c ~/.config/i3/config
systemctl --user is-active i3-focus-last.service i3-nm-applet.service
```

If the lock unit fails, [the session script](.local/bin/wm-session-start) tries to start `xss-lock` directly. After editing unit files, run `systemctl --user daemon-reload` and restart the affected services.

## System files

Stow skips [`etc/`](etc/). These settings affect the whole machine. Review each file and run only the install commands you want.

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
```

- **Battery** — Run `sudo systemctl restart upower` after installing the threshold override.
- **Touchpad** — Start a new X session.
- **Power key** — Reboot to apply the change.

[Back to contents](#contents)
