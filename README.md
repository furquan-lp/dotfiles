# Syed's Dotfiles

[![Neovim setup showing the mini.files explorer, inline color previews, split editing, floating editor, inline Git blame, AI selection transform, definition preview, and a labeled statusline with mode, Git branch, diff summary, LSP clients, file path, file type, encoding, line endings, buffer size, and line:column](docs/images/neovim-overview.png)](docs/images/neovim-overview.png)

[Setup](#setup) · [Neovim](#my-neovim-cheatsheet) · [System files](#system-files) · [i3 shortcuts](#config) · [IceWM](#icewm-session) · [Themes](#desktop-lightdark-switching) · [Wallpaper](#wallpaper-bitday) · [Rofi](#rofi-launcher) · [Clipboard](#clipboard-history-clipmenu) · [tmux](#my-tmux-cheatsheet)

## Setup

These dotfiles target Debian testing with Bash, i3 and IceWM on X11. GNU Stow links the checkout into `$HOME`. Review [`.gitconfig`](.gitconfig) for the Git identity and credential username and [`.bashrc`](.bashrc) for machine-specific paths, especially `PNPM_HOME` and `XAUTHORITY`.

### Link the dotfiles

The clone command uses GitHub SSH access. Create the directories below before running Stow so generated files such as `lazy-lock.json`, installed programs and systemd enablement links stay outside the checkout. [`.stow-local-ignore`](.stow-local-ignore) excludes the README, `docs/`, `etc/`, `.config/vim` and backups ending in `bak` or `old`.

```sh
sudo apt install git stow tmux fzf starship git-delta xclip wmctrl xdotool
git clone git@github.com:furquan-lp/dotfiles.git ~/dotfiles
mkdir -p ~/.local/bin ~/.local/lib ~/.local/share/applications ~/.local/share/backgrounds \
  ~/.local/share/cinnamon/applets ~/.config/systemd/user ~/.config/gtk-3.0 ~/.config/autostart \
  ~/.config/dunst ~/.config/nvim ~/.config/icewm
cd ~/dotfiles
stow --simulate --verbose .
```

Check the preview for conflicts such as an existing `~/.bashrc` and for untracked files you want to keep out of `$HOME`. Move conflicting files aside after saving any settings you want to keep. Run `stow .` from `~/dotfiles`, then open a new terminal to load the Bash aliases and `PATH`. Repeat the preview and `stow .` after pulling new files.

### First login

1. Install [Neovim and its tools](#profiles) and the [i3 packages and fonts](#i3-session).
2. Review and install the [system files](#system-files) you want on this machine.
3. Set up [theme switching](#desktop-lightdark-switching), [BitDay images](#wallpaper-bitday), [clipboard history](#clipboard-history-clipmenu) and the [Rofi menus](#rofi-launcher).
4. Enable the [session services](#session-services). In LightDM select **i3** for tiling or set up [IceWM](#icewm-session) for floating windows.

### Bash and Git

Interactive Bash uses vi editing, fzf bindings and the [Starship prompt](.config/starship.toml). It adds `~/.local/bin` to `PATH` and [starts tmux](#my-tmux-cheatsheet) in matching terminals. `xcopy` copies standard input to CLIPBOARD. The `xt80x24`, `xt80x43` and `xt132x43` resize aliases use `wmctrl` and `xdotool`.

Git uses `delta` for diffs and interactive staging, `zdiff3` conflict markers and the minimal Neovim profile for commit messages. In delta, `n` and `N` move between diff sections.

## My Neovim Cheatsheet

The leader and local leader are both `,`. For example, `<leader>sf` means `,sf`.

### Profiles

The full profile uses [lazy.nvim](.config/nvim/lua/config/lazy.lua) to install [plugins](.config/nvim/lua/plugins.lua) on first launch. Start with Neovim 0.12 or newer. On Debian testing the following packages cover the editor, Telescope searches, native builds and Tree-sitter parsers.

```sh
sudo apt install neovim ripgrep build-essential curl unzip tree-sitter-cli
nvim
```

The first launch needs network access. Check `:Lazy` for plugin status, `:Mason` for language tools and `:checkhealth` for missing dependencies. Install the runtimes for the languages you use, such as Node.js and npm, a JDK, Go or Python with venv support.

The minimal profile keeps the shared settings and skips plugins, language servers and project sessions. The Bash aliases are defined in [`.bashrc`](.bashrc).

| Command | Profile |
| --- | --- |
| `nvim` | Full |
| `NVIM_MINIMAL=1 nvim` or `nvi` | Minimal |
| `svim /etc/some-file` | Minimal through `sudoedit`. This alias expects `~/.local/bin/nvim`. |

If Neovim is installed at `/usr/bin/nvim`, adjust the `svim` alias or use `SUDO_EDITOR="env NVIM_MINIMAL=1 /usr/bin/nvim" sudoedit /etc/some-file`.

### Sessions (Full Profile)

[Sessions](.config/nvim/lua/sessions.lua) are keyed by working directory in `~/.local/share/nvim/sessions/`.

* Bare `nvim` restores the session. `nvim file` and `nvim .` start with the requested files or directory.
* The first instance in a directory owns the session until it quits, even when launched with file arguments. Only the owner saves on exit. Subsequent launches can reclaim a stale PID lock.
* Piped input and launches in `$HOME` skip sessions. Quitting with only unnamed or terminal buffers preserves the previous session.
* A bare launch can source `.nvim/session.vim` from the working directory if there is no saved central session with buffers. It removes that local file after processing it, unless restoration fails. Use `nvi` to skip session loading in an unfamiliar checkout.

### Colorschemes

The full profile uses Nord on macOS. Elsewhere [`theme.lua`](.config/nvim/lua/theme.lua) watches the [desktop mode file](#desktop-lightdark-switching) and applies `kanagawa-wave` in dark mode or `gruvbox` in light mode. Without a mode file, startup uses dark from 18:00 to 06:00. Choosing a different scheme with `:colorscheme` suspends automatic changes. The minimal profile uses the built-in `default` scheme with a transparent background and follows the same mode file. Without one, it uses the background color reported by the terminal.

### Automatic Behaviors

* Both profiles enable persistent undo, relative line numbers, smart-case search and a brief highlight on yank. Files reopen at the last cursor position except in commit and rebase buffers.
* Outside macOS, holding a Visual selection still for 200 ms copies it to the `*` register (PRIMARY on X11).
* The full profile opens Tree-sitter folds by default. When the language server supports it, pausing on a symbol highlights its references until the cursor moves.

### General & Editor

| Keymap | Mode(s) | Description |
| --- | --- | --- |
| `<Esc>` | Normal | Clears search highlighting. |
| `<C-h>` | Normal | Move focus to the left window. |
| `<C-l>` | Normal | Move focus to the right window. |
| `<C-j>` | Normal | Move focus to the lower window. |
| `<C-k>` | Normal | Move focus to the upper window. |
| `<leader>c` | Normal | Toggle compact or multiline Tree-sitter context in the full profile. |

### Buffers & Files

| Keymap | Normal mode |
| --- | --- |
| `<leader>bd` | Close the other buffers. |
| `<leader>yp` | Copy the path relative to the working directory to CLIPBOARD. |
| `<leader><Tab>` / `<S-Tab>` | Cycle forward or backward through file buffers in the full profile. |
| `<leader>l` | Switch to the last file buffer in the full profile. |
| `<leader>E` | Toggle `mini.files` at the current file’s directory in the full profile. |

Cycling skips files visible in other windows of the same tab, unnamed buffers, terminals and plugin URIs. The floating preview closes after 500 ms.

| Inside `mini.files` | Open the entry in |
| --- | --- |
| `<C-x>` / `<C-v>` | A horizontal or vertical split |
| `<C-t>` | A new tab |
| `<C-f>` | A centered floating window, closing the explorer |

### Terminal

The two full-profile toggles share a shell. Hiding its window keeps the terminal job running.

| Keymap | Mode(s) | Description |
| --- | --- | --- |
| `<Esc><Esc>` | Terminal | Exit terminal mode and return to Normal mode. |
| `<leader>tv` | Normal | Toggle the shared terminal in a vertical split (full profile). |
| `<leader>tf` | Normal | Toggle the shared terminal in a centered float (full profile). |

### Search (Telescope, Full Profile)

| Keymap | Mode(s) | Description |
| --- | --- | --- |
| `<leader>sf` | Normal | **S**earch **F**iles (includes hidden files, respects .gitignore). |
| `<leader>sg` | Normal | Live grep in the working directory. |
| `<leader>sw` | Normal | **S**earch for the current **W**ord under the cursor. |
| `<leader>s/` | Normal | Live grep in open files. |
| `<leader>sp` | Normal | Live grep in a directory. Leave the prompt blank or enter `%` for the current file’s directory. |
| `<leader>/` | Normal | Fuzzily search within the current buffer. |
| `<leader>sh` | Normal | **S**earch **H**elp tags. |
| `<leader>sk` | Normal | **S**earch **K**eymaps. |
| `<leader>sd` | Normal | **S**earch **D**iagnostics (LSP errors, warnings). |
| `<leader>ss` | Normal | List Telescope pickers. |
| `<leader>sr` | Normal | Resume the last Telescope search. |
| `<leader>s.` | Normal | **S**earch **R**ecent files (oldfiles). |
| `<leader>sn` | Normal | **S**earch **N**eovim config files. |
| `<leader><leader>` | Normal | Find existing buffers. In the picker, `<C-d>` (insert mode) or `dd` (normal mode) deletes the selected buffer. |

Inside any picker, `<C-x>` / `<C-v>` / `<C-t>` (Telescope defaults) open the selection in a horizontal split, vertical split, or new tab, and `<C-f>` opens it in a centered floating window (entries without a file path fall back to the default action).

### Editing & Text Objects (Full Profile)

| Keymap | Mode | Action |
| --- | --- | --- |
| `gcc` | Normal | Toggle comments on the current line. |
| `gc` | Normal / Visual | Comment or uncomment a motion or selection. `gcip` targets the paragraph. |
| `sa{motion}{char}` | Normal | Add a surrounding pair. `saiw"` quotes the word under the cursor. |
| `sa{char}` | Visual | Surround the selection. |
| `sd{char}` | Normal | Delete a surrounding pair. |
| `sr{from}{to}` | Normal | Replace a surrounding pair. |

### LSP (Language Server Protocol, Full Profile)

[Mason](.config/nvim/lua/plugins.lua) installs servers for Clojure, Python, TypeScript, Lua, Go, Java, Astro, CSS and Tailwind CSS. The TypeScript server is limited to TypeScript filetypes. Flow runs separately via `npx --no-install flow lsp` and needs a local installation.

These mappings become available when a server attaches to a buffer.

| Keymap | Mode(s) | Description |
| --- | --- | --- |
| `grn` | Normal | **R**e**n**ame the symbol under the cursor. |
| `gra` | Normal / Visual | Trigger a code **A**ction. |
| `grr` | Normal | Go to **R**eferences (via Telescope). |
| `gri` | Normal | Go to **I**mplementation (via Telescope). |
| `grd` | Normal | Go to **D**efinition (via Telescope). |
| `grv` | Normal | Go to Definition in a **v**ertical split. |
| `grx` | Normal | Go to Definition in a horizontal split. |
| `grp` | Normal | **P**eek the definition in a small float at the cursor. Leaving the float closes it. |
| `grD` | Normal | Go to **D**eclaration. |
| `grt` | Normal | Go to **T**ype **D**efinition (via Telescope). |
| `gO` | Normal | Show d**O**cument symbols (via Telescope). |
| `gW` | Normal | Show **W**orkspace symbols (via Telescope). |

### Diagnostics

| Keymap | Mode(s) | Description |
| --- | --- | --- |
| `[d` | Normal | Go to the previous diagnostic message. |
| `]d` | Normal | Go to the next diagnostic message. |
| `<leader>e` | Normal | Show diagnostics in a floating window. |
| `<leader>q` | Normal | Open diagnostics in the location list. |
| `<leader>sd` | Normal | Search diagnostics with Telescope (full profile). |

### Autocompletion (`blink.cmp` with super-tab preset, Full Profile)

The full profile uses LuaSnip and completion sources for LSP, paths, snippets and LazyDev. Documentation opens automatically after 500 ms.

| Keymap | Mode | Description |
| --- | --- | --- |
| `<Tab>` | Insert | Accept a completion or advance to the next snippet placeholder. |
| `<S-Tab>` | Insert | If a snippet is active, move to the previous placeholder. |
| `<C-Space>` | Insert | Open completion or toggle documentation. |
| `<C-e>` | Insert | Cancel completion. |
| `<C-n>` / `<Down>` | Insert | Select the next item in the menu. |
| `<C-p>` / `<Up>` | Insert | Select the previous item in the menu. |
| `<C-b>` / `<C-f>` | Insert | Scroll documentation up or down. |
| `<C-k>` | Insert | Toggle signature help window. |

### AI Ghost Completions (Full Profile)

[Inline suggestions](.config/nvim/lua/autocomplete.lua) start **off**. When enabled, a 400 ms typing pause sends the current line and up to 60 lines above and 20 lines below it to the selected backend. Keep suggestions off in buffers containing sensitive data.

| Backend | Configured model | Requirement |
| --- | --- | --- |
| `deepseek` (default) | `deepseek-v4-flash` | `~/.config/llm/secrets/deepseek` |
| `mistral` | `codestral-2508` | `~/.config/llm/secrets/mistral-free` |
| `qwen` | `qwen/qwen3-coder` via OpenRouter | `~/.config/llm/secrets/openrouter` |
| `claude` | `haiku` | Authenticated `claude` CLI on `PATH` |

HTTP backends use `curl`. At startup, a missing DeepSeek key file selects the Claude CLI if available. If neither is available, the completion commands and mappings are skipped. To start with another backend, change `backend` in `lua/autocomplete.lua`.

* `<leader>ta` or `:ClaudeCompleteToggle` toggles suggestions. `:ClaudeCompleteBackend mistral` switches the active backend for this instance.
* Press `<C-l>` in Insert mode to accept. Typing, moving the cursor or leaving Insert mode dismisses the suggestion.

### AI Selection Transform (Full Profile)

[Selection transforms](.config/nvim/lua/transform.lua) are independent of the completion toggle. The mapping requires `curl` and a readable `~/.config/llm/secrets/openrouter` at startup.

Select text in Visual mode and press `<leader>ai`. Enter an instruction and press `Enter` to submit or `Esc` to cancel. The request sends the filename, language, instruction, **entire selected lines** and up to 48,000 bytes of surrounding text to OpenRouter. The configured model is `openai/gpt-5.6-luna`. A changed buffer invalidates the response. Press `u` to undo an applied edit.

### Formatting (`conform.nvim`, Full Profile)

`<leader>f` formats the buffer or Visual selection. Install `prettierd` or `prettier` and `shfmt` separately for the file types below. Save-time formatting has a one-second timeout and skips C, C++ and Java. Both paths fall back to the language server when no configured formatter is available. Check `:ConformInfo` for the active formatter.

| File type | Formatter |
| --- | --- |
| Lua | `stylua` via Mason |
| Java (manual) | `palantir-java-format` via Mason |
| JavaScript, JSX, TypeScript, TSX, JSON, Astro | First available of `prettierd` and `prettier` |
| Shell (`sh`) | `shfmt` |

### Git (`gitsigns.nvim`, Full Profile)

Current-line git blame annotations are enabled by default (1s delay, end of line).

| Command/Key | Mode(s) | Description |
| --- | --- | --- |
| `<leader>gb` | Normal | Show a detailed git blame popup for the current line. |
| `<leader>gd` | Normal | Preview the current git hunk in a floating window. |
| `:Gitsigns toggle_current_line_blame` | Command | Toggle the git blame annotation for the current line. |
| `:Gitsigns nav_hunk next` / `:Gitsigns nav_hunk prev` | Command | Jump between hunks (no keymaps are configured for hunk navigation). |

### Java

| Keymap | Mode(s) | Description |
| --- | --- | --- |
| `<leader>r` | Normal | Save and run in a terminal split. The nearest `run` script at or above the file’s directory receives the file path. Without one, Neovim uses `java File.java`. |

### Other Plugins (Full Profile)

* `guess-indent.nvim` detects indentation. `mini.indentscope` draws scope guides and `mini.trailspace` highlights trailing spaces. Use `:lua MiniTrailspace.trim()` to remove them.
* `mini.clue` shows prefix hints and `mini.statusline` shows the cursor position. `mini.git` provides `:Git`.
* `fidget.nvim` shows LSP progress. `hardtime.nvim` prompts for more efficient motions. `smear-cursor.nvim` animates the cursor and `nvim-colorizer.lua` previews colors.
* `nvim-treesitter-context` shows the enclosing scopes. `<leader>c` switches the multiline threshold between 1 and 18 lines.

## System Files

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

Start a new X session for the touchpad settings. Reboot to apply the power-key change safely. In i3, logind normally suspends on lid closure. Its 30-second holdoff after startup or resume allows time for display detection.

## i3 Session

This setup assumes a working X11 desktop with LightDM, a systemd user session and either PipeWire with `pipewire-pulse` or PulseAudio. The shared theme script needs the GSettings schemas in `cinnamon-common`, `cinnamon-desktop-data`, `xapps-common` and `gsettings-desktop-schemas`. The clipboard service uses `csd-clipboard` from `cinnamon-settings-daemon`. The packages below cover the i3 session on this Debian testing machine.

```sh
sudo apt install i3 i3lock i3status suckless-tools dex snixembed xss-lock picom xwallpaper imagemagick \
  xsettingsd xdg-desktop-portal-gtk mate-polkit xautolock upower poweralertd brightnessctl \
  playerctl dunst pulseaudio-utils util-linux network-manager network-manager-applet nm-connection-editor \
  python3-gi gir1.2-glib-2.0 gir1.2-nm-1.0 bluez blueman rofi alacritty xsel cinnamon-settings-daemon \
  cinnamon-common cinnamon-desktop-data xapps-common gsettings-desktop-schemas \
  dbus-bin libglib2.0-bin x11-utils x11-xserver-utils x11-xkb-utils procps psmisc fonts-noto-core \
  fontconfig breeze-cursor-theme qt5-gtk-platformtheme qt6-gtk-platformtheme xdg-utils unzip
```

Install `DroidSansMNerdFont-Regular.otf` and `DroidSansMNerdFontPropo-Regular.otf` from DroidSansMono Nerd Fonts in `~/.local/share/fonts/`. Run `fc-cache -f`. Alacritty uses the regular face. i3bar uses Propo for status icons alongside Noto Sans. Install the [GTK and icon themes](#desktop-lightdark-switching) separately.

### Session services

Run these commands as the desktop user after linking the dotfiles. Omit `bitday-wallpaper.service` if you’re skipping [BitDay](#wallpaper-bitday). Enable the [theme service and timer](#desktop-lightdark-switching) and [clipmenud](#clipboard-history-clipmenu) as described below.

```sh
systemctl --user daemon-reload
systemctl --user enable picom.service xsettingsd.service snixembed.service \
  csd-clipboard.service i3-focus-last.service i3-nm-applet.service \
  bitday-wallpaper.service battery-idle-suspend.service
```

[`wm-session-start`](.local/bin/wm-session-start) exports the display and desktop to systemd and D-Bus, starts the [lock watcher](#locking) and activates the selected session target. Once the tray watcher is ready, `dex` runs XDG autostart entries including `mate-polkit` for authentication.

Both [i3](.config/systemd/user/i3-session.target) and [IceWM](.config/systemd/user/icewm-session.target) request [`wm-session.target`](.config/systemd/user/wm-session.target). It pulls in the compositor, GTK settings, battery alerts, wallpaper, clipboard persistence and `graphical-session.target` for clipmenud and theme switching. The last WM to log out releases these services. Both sessions use snixembed for tray icons. The i3 IPC helper and hidden network applet stay specific to i3. Cinnamon and these WMs share a user bus, so prefer separate logins over simultaneous sessions as the same user.

### Installation checks

From an i3 terminal, check the configuration, services and sleep inhibitor. Expect the i3 target and the lock watcher for this login to be active, with one `xss-lock` sleep inhibitor.

```sh
i3 -C -c ~/.config/i3/config
systemctl --user is-active i3-session.target "i3-lock@$XDG_SESSION_ID.service"
systemctl --user --failed
systemd-inhibit --list
```

### Config

[`.config/i3/config`](.config/i3/config) binds `$mod` to **Super** (the Windows key). See [Rofi](#rofi-launcher) for the launcher, window switcher and device menus and [dunst](#notifications-dunst) for notification controls.

| Shortcut | Action |
| --- | --- |
| `Super+Enter` | Open Alacritty. `Alt+Enter` toggles Alacritty fullscreen. |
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
| `Super+Shift+c` / `Super+Shift+r` | Reload the config or restart i3 in place. Neither reruns the login commands. |
| `Super+Shift+e` | Ask to exit i3 and end the X session. |

[`i3-focus-last`](.local/bin/i3-focus-last) uses recent focus events to select a window on the current workspace. After `Super+a` it treats the parent’s most recently focused child as current. After an i3 restart it uses the tree’s focus order until it receives new events. In nested layouts that order can only approximate the previous history.

* **Input.** Focus follows clicks and keyboard commands. The US layout uses Right Alt as AltGr, with `AltGr+4` for ₹. Repeat starts after 500 ms at 33 repeats per second.
* **Windows.** Tiled windows have a one-pixel border, hidden for a lone window. Floating windows have no border. The focused border, tab and workspace use `#2d4f67` in dark mode and `#458588` in light mode. Focused text uses `#dcd7ba` and `#000000` respectively.
* **Bar.** Hold Super to show the bottom bar. Urgent workspaces also reveal it. [i3status](.config/i3status/config) shows Wi-Fi, ALSA default-device volume, battery percentage relative to the last full charge, remaining time and the clock. The tray is on the primary output.
* **Qt.** [`.xsessionrc`](.xsessionrc) sets `QT_QPA_PLATFORMTHEME=gtk3` in i3 for Qt 5 and 6 applications.

### Locking

Choose **Lock Screen** in Rofi or run `loginctl lock-session`. `xss-lock` also handles suspend and the X screensaver, set to 15 minutes of inactivity. The screen powers down after 16 minutes idle.

At login, `wm-session-start` starts [`i3-lock@.service`](.config/systemd/user/i3-lock@.service) with the logind session ID. The unit needs no separate enable step. If the service cannot start, the script launches `xss-lock` directly. Systemd restarts a failed watcher after any surviving locker exits.

[`i3-lock`](.local/bin/i3-lock) dismisses the user’s Rofi menus on the current display, passes the sleep inhibitor to `i3lock` and retries locker failures. The inhibitor has a timeout. A persistent keyboard or pointer grab can still delay locking beyond that timeout.

The lock screen shows the [BitDay](#wallpaper-bitday) image that was on screen when it locked and keeps it until unlock. `i3lock` doesn’t scale images, so a larger display shows a plain color around it. Without a wallpaper image, the whole screen is that color.

### Compositor (picom)

[`picom.conf`](.config/picom/picom.conf) enables GLX, vsync, shadows, fades and blur behind translucent windows. Rofi uses 12 px corners, dunst and GTK menus use 9 px. Menus and tooltips appear immediately. Picom skips shadows on the bar, fullscreen and hidden windows, and windows with GTK client-side decorations. Firefox popups keep their own styling.

[`picom.service`](.config/systemd/user/picom.service) selects a profile using the desktop name exported by `wm-session-start`. The [i3 profile](.config/picom/i3.conf) links to the shared defaults. The [IceWM profile](.config/picom/ICEWM.conf) includes those defaults and sets a softer shadow 12 px below the window. [`picom.desktop`](.config/autostart/picom.desktop) disables the separate XDG autostart entry.

### Notifications (dunst)

D-Bus starts dunst on demand. [`dunstrc`](.config/dunst/dunstrc) displays up to five notifications at the top right of the monitor with keyboard focus. Low urgency lasts five seconds, normal lasts eight and critical stays until dismissed. The history holds 30 notifications.

| Shortcut or mouse button | Action |
| --- | --- |
| `Super+n` / right click | Close the newest notification or the one clicked. |
| `Super+Ctrl+n` / middle click | Close all. |
| `Super+grave` | Recall the last notification from history. |
| `Super+Shift+grave` | Show actions for the newest notification in Rofi. |
| Left click | Run the default action and close the notification. |

### Hardware keys

[`osd`](.local/bin/osd) serializes repeated presses per control. Dunst updates one popup per control, closes it after 1.5 seconds and leaves it out of history. Failed commands and unreadable device states produce an error message.

* **Audio.** `pactl` adjusts the default output in five-percentage-point steps, scaling channels together and limiting the loudest to 100%. Raising volume also unmutes. Speaker and microphone mute keys toggle the default output and input independently.
* **Brightness.** `brightnessctl` changes the backlight by 5% per press and keeps the minimum above zero.
* **Media.** Both Play and Pause toggle playback. Next and Previous skip tracks. `playerctl` uses the first listed player for the action and metadata. If the player hasn’t confirmed a playback state change after three checks, the popup says **Play/pause**. An unchanged track shows **Next track** or **Previous track**.

### Battery

`poweralertd` reports charger changes and UPower warnings. With the [system files](#system-files) on this machine, low is 10%, critical is 5% and the action threshold is 2%. Check `upower -d` for the effective action. **This laptop reports `PowerOff`**, so save work before the action threshold.

After an hour idle, `xautolock` runs [`battery-idle-suspend`](.local/bin/battery-idle-suspend). It requires a discharging system battery and no online external supply, including USB-C, USB PD and wireless chargers. Peripheral batteries are ignored. Unknown power states skip suspend. Unplugging after an idle check on AC does not immediately trigger suspend.

## IceWM session

Select **IceWM Session** in LightDM. IceWM manages floating windows and four workspaces. IceWM supplies the bottom panel and tray. Press Super+D for Rofi or right-click the desktop and choose **Applications** from the [mouse menu](.config/icewm/menu). Fullscreen hides the panel. For example, press Alt+Enter in fullscreen Alacritty to return to a window.

| Action | Control |
| --- | --- |
| Open apps, switch windows, clipboard, network, Bluetooth and tray menus | [Shared Rofi shortcuts](#rofi-launcher) |
| Move or resize | Drag the title bar to move. Super+left-drag moves from inside a window. Super+right-drag near a corner resizes. |
| Resize with just the mouse | Drag any edge or corner of a restored window. Grab just outside its visible edge for an IceWM title bar, or just inside for a GTK header bar. |
| Keyboard resize | Alt+F8, arrows, Enter. The title-bar menu's **Size** command also expects arrows. |
| Half screen, maximize, restore | Super+Left/Right, Super+Up, Super+Down |
| Change workspace | Click a workspace number, scroll over the switcher or press Super+1–4. Add Shift to take the window along. |
| Fullscreen, close, lock | Super+F, Alt+F4, Super+L |
| Restart IceWM, log out | Super+Shift+R, Super+Shift+E |

[Preferences](.config/icewm/preferences) contain window actions. [Keys](.config/icewm/keys) launch programs, including the same notification and hardware controls as i3. The [toolbar](.config/icewm/toolbar) opens Firefox, Nemo and [IceWM Settings](.local/bin/icewm-settings). Click a grouped application icon to choose a window. The desktop menu includes volume controls.

Four workspace numbers follow the three shortcuts, before the grouped applications. A blue highlight marks the active workspace. IceWM handles the tray and battery percentage. Click the clock for a [popup calendar](.local/bin/icewm-calendar). Escape or an outside click dismisses it. The far-right strip shows the desktop.

### Install alongside i3

Use the [shared session packages](#i3-session), [Orchis and Flat Remix themes](#desktop-lightdark-switching) and [user services](#session-services). Create the IceWM directory **before** Stow so generated themes, state and history stay outside the checkout. On Debian testing run the following from the checkout before the first IceWM login.

```sh
sudo apt install --no-install-recommends icewm libgtk-3-bin nemo xdotool gir1.2-gtk-3.0
mkdir -p ~/.config/icewm
stow --simulate --verbose .
stow .
~/.local/bin/orchis-icewm
systemctl --user daemon-reload
```

[orchis-icewm](.local/bin/orchis-icewm) builds native pixmaps from Orchis Compact frame colors and the Flat Remix symbolic window icons used by Cinnamon. Both palettes have dark 32 px title bars with close, minimize and maximize on the left. GTK header bars follow the same button order through xsettingsd.

Floating windows with Orchis title bars have a 5 px mouse target around the frame. A [Picom shader](.config/picom/icewm-frame.glsl) hides the frame tint while keeping the shadow visible. Keep `Alpha=1` and the compositor enabled. Setting both border sizes to zero disables IceWM’s resize handles. [Xsession](.xsessionrc) sets the resize area for GTK header bars separately. Reopen GTK applications after changing that stylesheet. See the [resize tests](docs/icewm-plan.md) for details.

Rerun `orchis-adw-combine` after updating the GTK 4 stylesheet generator. After updating Orchis, rerun both generators and restart IceWM with Super+Shift+R. After updating Flat Remix, rerun `orchis-icewm` and restart IceWM. The [theme timer](#desktop-lightdark-switching) changes menus and applications, restarting only the WM when its theme changes.

[Startup](.config/icewm/startup) sets the keyboard and idle timers, then starts [the session target](.config/systemd/user/icewm-session.target). IceWM owns the XEmbed tray. The [snixembed service](.config/systemd/user/snixembed.service) supplies the watcher used by Rofi. The [shutdown hook](.config/icewm/shutdown) stops the target on logout. Check the session with the following commands.

```sh
systemctl --user is-active icewm-session.target wm-session.target snixembed.service "i3-lock@$XDG_SESSION_ID.service"
systemctl --user --failed
journalctl --user -b -u snixembed -u theme-switch
```

To switch back, log out and choose **i3** or **Cinnamon** in LightDM. To restore stock IceWM, move `~/.config/icewm` to a backup outside the Stow checkout while logged out of IceWM. Stow will recreate its links on the next run. Keep the shared services enabled for i3.

## Desktop Light/Dark Switching

[`theme-switch`](.local/bin/theme-switch) runs at login and at 06:00 and 18:00 local time. `theme-switch auto` selects dark from 18:00 to 06:00. Use `theme-switch light` or `theme-switch dark` to override it until the next automatic run.

Install the GTK and icon themes separately. The following names match the script.

| Resource | Light | Dark |
| --- | --- | --- |
| GTK 3 | `Orchis-Compact` | `Orchis-Dark-Compact` |
| GTK 4 CSS source | `Orchis-Light-Compact` | `Orchis-Dark-Compact` |
| Icons | `Flat-Remix-Black-Light` | `Flat-Remix-Grey-Dark` |
| i3 and Alacritty | Gruvbox Light | Kanagawa |

For daytime tray icons on IceWM’s dark panel, also install `Flat-Remix-Black-Light-darkPanel`.

Put the Orchis directories in `~/.themes/` and the icon themes in `~/.local/share/icons/`. [`orchis-adw-combine`](.local/bin/orchis-adw-combine) regenerates `gtk.css`, `gtk-dark.css` and the `assets` link under `~/.config/gtk-4.0/`. Back up custom files there before running it. After installing or updating Orchis, run the helper from a graphical session.

```sh
~/.local/bin/orchis-adw-combine
systemctl --user daemon-reload
systemctl --user enable --now theme-switch.timer theme-switch.service
```

`theme-switch` writes `dark` or `light` to `~/.local/state/theme-switch/mode` for Neovim, Rofi and tmux. It also updates the desktop settings and generated files below.

* **Cinnamon desktop theme** (the same Orchis names; the light one needs `orchis-cinnamon-fix`).
* **GTK and portals.** [`i3-portals.conf`](.config/xdg-desktop-portal/i3-portals.conf) selects the GTK portal. IceWM uses the same portal configuration. The script updates the GNOME and XApp color-scheme settings and writes `gtk-interface-color-scheme` to `~/.config/gtk-4.0/settings.ini`. Some GTK 4 applications read this only at launch.
* **X settings.** The script combines [`base.conf`](.config/xsettingsd/base.conf) with the GTK and icon theme names in `~/.local/state/theme-switch/xsettingsd.conf` and reloads xsettingsd. The base config and [`.Xresources`](.Xresources) both specify 105.6 DPI and a 24 px Breeze cursor. Rerun `theme-switch` after editing `base.conf`.
* **i3 and dunst.** The script merges the [i3 palette](.config/i3) into X resources, reloads i3 and generates `~/.config/dunst/dunstrc.d/50-theme.conf` from the [dunst palettes](.config/dunst). This file also sets the icon theme and the path to `rofi-dmenu`. A running dunst reloads it.
* **`orchis-cinnamon-fix`** patches the light Orchis Cinnamon themes for Cinnamon 6.6, whose menu, calendar and power applets use style classes Orchis doesn't style ([Orchis#583](https://github.com/vinceliuice/Orchis-theme/issues/583)). For those, Cinnamon falls back to its default stylesheet, which is dark-only: the menu sidebar and highlights come out dark and the calendar and battery text white-on-white. The script appends, between marker comments, the default rules for those classes without their colours (copied from `/usr/share/cinnamon/theme/cinnamon.css` when it runs) plus colours from Orchis' light palette.

**`.config/gtk-3.0/gtk.css`** holds GTK3 overrides: a stronger shadow under the white desktop icon labels (`nemo-desktop`). Orchis replaces Nemo's own label shadow with a faint one that washes out on BitDay's daytime sky.

For Cinnamon, also run `orchis-cinnamon-fix` after updating Orchis or Cinnamon.

### Terminal themes

* [Alacritty](.config/alacritty/alacritty.toml) imports the generated link `~/.local/state/theme-switch/alacritty.toml`. It points to the selected file under [`.config/alacritty/themes/`](.config/alacritty/themes).
  * Muffin 6.6.3 doesn't give new Alacritty windows focus on X11 ([linuxmint/muffin#772](https://github.com/linuxmint/muffin/issues/772), fixed upstream after 6.6.3), so `.bashrc` has the window's first shell activate it with `xdotool`. Files opened from Nemo run `alacritty -e nvim` without a shell, so Neovim's `init.lua` does the same. Remove both once Debian's Muffin includes the fix (check with `dpkg-query -W muffin`). They're harmless in i3.
* [tmux](#my-tmux-cheatsheet) reads the mode at startup. `theme-switch` applies the matching status colors to the default server. It also makes tmux refresh its cached terminal background, so programs that follow theme changes (such as `claude` with its `auto` theme) switch live. This can take about 30 seconds if tmux checked the background recently. `codex` still needs a restart.
* In XTerm, Bash runs [`uxterm-setcolor`](.local/bin/uxterm-setcolor) when the clock enters a new light or dark period and a shell starts. It loads `~/.Xresources` and the corresponding [XTerm palette](.config/X11), then updates the terminal and tmux colors.

## Wallpaper (BitDay)

[`schedule.sh`](.config/bitday/schedule.sh) sets the local times for 12 images. Each ten-minute fade finishes at the listed time. Mid Morning arrives at 06:15, Mid Evening at 17:45 and Early Night at 19:00.

Download `BitDay-1920x1080.zip` from [BitDay](https://bitday.me/download/#wallpapers). Run these commands in the download directory. The script expects all 12 PNG files with the names in the schedule.

```sh
mkdir -p ~/Pictures/walls/bitday
unzip -j BitDay-1920x1080.zip '1920x1080/*' -d ~/Pictures/walls/bitday
```

**i3 and IceWM** use [`bitday-wallpaper`](.local/bin/bitday-wallpaper), enabled with the other [session services](#session-services). It sets the image with `xwallpaper` and blends frames with ImageMagick 7 every 15 seconds during a fade. It checks the clock at least once a minute while awake and redraws after RandR display changes. After editing the schedule in either session, run `systemctl --user restart bitday-wallpaper.service`.

On Debian, [.xsessionrc](.xsessionrc) adds `--nobg` to `icewm-session` so `icewmbg` cannot clear BitDay’s wallpaper during a restart or theme change. For sessions started without that flag, `SupportSemitransparency=0` in the [IceWM preferences](.config/icewm/preferences) preserves the wallpaper reference Picom reads from `_XROOTPMAP_ID`.

For Cinnamon, rerun `bitday-timed-xml` after schedule changes.

**Cinnamon** plays `.local/share/backgrounds/bitday-timed.xml`, a GNOME timed-slideshow XML, natively in `csd-background`.

* **`bitday-timed-xml`** (`.local/bin/`) generates the XML from the schedule, so don't edit the XML. It then makes `csd-background` reload it. It works around a bug in Cinnamon's wallpaper code (`gnome-bg.c` in libcinnamon-desktop): after drawing a slide, it schedules the next redraw a whole slide's duration later rather than at the slide's end, so one slide per image would change the wallpaper up to hours late and almost never draw the fades. So each image is split into 5-minute slides (a change is at most 5 minutes late), and each fade lasts 10 minutes, so a redraw always lands inside it. The lock screen works out the current image itself, so it isn't affected.
* **`bitday-resume-watch.service`** fixes the same lag after a suspend: those timers count only time awake, so after a resume the desktop would keep the image from before the suspend for up to 5 minutes. It runs `.local/bin/bitday-resume-watch`, which waits for logind's `PrepareForSleep(false)` on the system bus and touches the XML's link, which makes `csd-background` reload it (it watches the link itself, not the file it points to). It runs only in Cinnamon.

For Cinnamon, configure the timed wallpaper after extracting the images.

```sh
gsettings set org.cinnamon.desktop.background picture-uri "file://$HOME/.local/share/backgrounds/bitday-timed.xml"
bitday-timed-xml   # if the images aren't in ~/Pictures/walls/bitday, pass their directory
systemctl --user enable --now bitday-resume-watch.service
```

The committed XML has absolute paths under `/home/syedf`; `bitday-timed-xml` rewrites them for the current home directory.

## Rofi Launcher

[`rofi-launcher`](.local/bin/rofi-launcher) reads the mode file each time it opens. It uses `kanagawa-wave` for dark mode and the bundled `gruvbox-light` otherwise. [`compact.rasi`](.config/rofi/themes/compact.rasi) sets the size, spacing, font and 75% panel opacity. [`rofi-dmenu`](.local/bin/rofi-dmenu) uses the same launcher for scripted menus. Press the key that opened the applications menu again to close it.

| Key / Action | Opens |
| --- | --- |
| `Super+d` (i3 and IceWM) / `Super` (Cinnamon) | Applications (`-show drun`) |
| `Super+Space` | Open windows (`-show window`) |
| `Ctrl+Alt+V` | Clipboard history (see [below](#clipboard-history-clipmenu)) |
| `Super+Shift+t` (i3 and IceWM) | Tray apps' menus (`rofi-tray`) |
| `Super+Shift+n` (i3 and IceWM) | Wi-Fi (`rofi-wifi`) |
| `Super+Shift+b` (i3 and IceWM) | Bluetooth (`rofi-bluetooth`) |
| Debian logo (Cinnamon) | Applications |

### Tray and device menus

[`rofi_menu.py`](.local/lib/rofi_menu.py) keeps each label and icon on one row and validates the chosen index before dispatching an action. When names repeat, **Forget** shows the Wi-Fi profile UUID and **Remove** shows the Bluetooth address. Wi-Fi and Bluetooth report results through dunst. The NetworkManager and Blueman settings windows open centered and floating.

* [**Tray**](.local/bin/rofi-tray) lists `App › Open` and searchable submenu actions. In i3 and IceWM, `snixembed` supplies the StatusNotifier watcher and tray icons. XEmbed-only applications have no D-Bus menu. Discovery allows 300 ms for the parallel scan, followed by a shared 600 ms for app properties and menus. A slow submenu can leave the initial layout visible.
* [**Wi-Fi**](.local/bin/rofi-wifi) shows actions, the current network and nearby networks by signal. New results appear at the bottom. It distinguishes security types, rechecks the SSID and prefers saved profiles compatible with the adapter and access point. New personal networks use a masked password prompt. **More settings** opens `nm-connection-editor` for hidden, enterprise and other advanced networks. When activation fails, the menu attempts to remove only the profile it just created and reports cleanup errors. **Forget a network** reports success after NetworkManager confirms deletion.
* [**Bluetooth**](.local/bin/rofi-bluetooth) lists paired devices with connected devices first and battery levels when available. Select a device to connect or disconnect. **Scan for new devices** lists named devices as they appear. Selecting one pairs, trusts and connects it. The menu also supports removing devices and switching Bluetooth on or off.

[`i3-nm-applet.service`](.config/systemd/user/i3-nm-applet.service) supplies authentication prompts for saved networks and VPNs. Private settings under `$XDG_RUNTIME_DIR/i3-nm-applet` hide the icon and suppress duplicate network notifications. The [autostart override](.config/autostart/nm-applet.desktop) prevents a second copy.

`blueman-applet` handles pairing prompts. To hide its tray icon, check `gsettings get org.blueman.general plugin-list`. On a fresh setup run `gsettings set org.blueman.general plugin-list '["!StatusIcon"]'`. If you have custom entries, preserve them when adding `!StatusIcon`.

### Session actions

In i3 and IceWM, search the application list for **Lock Screen**, **Log Out**, **Restart** or **Shut Down**. Lock Screen runs `loginctl lock-session` without a confirmation prompt. IceWM confirms logout itself. The remaining actions use [`rofi-confirm`](.local/bin/rofi-confirm) with **No** selected. **Restart** reboots the computer. Use `Super+Shift+r` to restart just the window manager.

The [desktop entries](.local/share/applications) use `OnlyShowIn` to select the actions for each session.

* **`rofi-menu@syedf`** (`.local/share/cinnamon/applets/`) is a Cinnamon panel button that runs `rofi-launcher -show drun`.
* **`.local/share/applications/rofi-{lock,logout,restart,shutdown}.desktop`** add Lock Screen, Log Out, Restart and Shut Down to the application list in Cinnamon, using Cinnamon's own commands and confirmation dialogs.

In i3 the keybindings are in the [i3 config](#config). In Cinnamon, add the applet to the panel through Applets settings, and set the keybindings:

```sh
kb=/org/cinnamon/desktop/keybindings
bind() {   # bind <id> <name> <command> <key>
  dconf write $kb/custom-keybindings/$1/name "'$2'"
  dconf write $kb/custom-keybindings/$1/command "'$3'"
  dconf write $kb/custom-keybindings/$1/binding "['$4']"
}
bind custom0 'Clipboard history (clipmenu)' "$HOME/.local/bin/clipmenu-clip" '<Primary><Alt>v'
bind custom1 'rofi drun' "$HOME/.local/bin/rofi-launcher -show drun" 'Super_L'
bind custom2 'rofi window' "$HOME/.local/bin/rofi-launcher -show window" '<Super>space'
dconf write $kb/custom-list "['custom0', 'custom1', 'custom2']"   # replaces the list: add any other custom keys
```

## Clipboard History (clipmenu)

**Ctrl+Alt+V** opens the text history in Rofi. [`clipmenu.conf`](.config/clipmenu/clipmenu.conf) records explicit CLIPBOARD copies such as `Ctrl+C`, terminal `Ctrl+Shift+C` and Neovim `"+y`. It deduplicates entries and skips PRIMARY (select and middle-click).

### Install clipmenu

Build [clipmenu](https://github.com/cdown/clipmenu#installation) in a separate directory. The [upstream Makefile](https://github.com/cdown/clipmenu/blob/develop/Makefile) accepts `PREFIX`. The [user service](.config/systemd/user/clipmenud.service) and [Rofi wrapper](.local/bin/clipmenu-rofi) expect the executables under `~/.local/bin`.

```sh
sudo apt install build-essential libx11-dev libxfixes-dev rofi xsel
mkdir -p ~/src ~/.local/state
git clone https://github.com/cdown/clipmenu.git ~/src/clipmenu
make -C ~/src/clipmenu PREFIX="$HOME/.local" install
systemctl --user daemon-reload
systemctl --user enable --now clipmenud.service
```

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

**History persists across reboots in plaintext** under `~/.local/state/clipmenu.<version>.<uid>`. Use `clipctl cache-dir` to see the location and `clipctl status` to check recording. No password-manager exclusion is configured. Before copying sensitive text, run `clipctl disable`. Clear CLIPBOARD with `xsel --clipboard --clear` before running `clipctl enable`. Deleting a history entry leaves copies held by other applications intact.

`clipdel -d '<regex>'` deletes matching history entries. If diodon is installed, hide its autostart entry (Startup Applications in Cinnamon) so the two don't fight over the clipboard.

## My Tmux Cheatsheet

The prefix is **`Ctrl+a`**. Press it twice to send a literal `Ctrl+a`. `Ctrl+b` is unbound.

Interactive Bash runs `exec tmux` when `TERM` is `alacritty` or `xterm-256color`, unless `TMUX` is set, `TERM_PROGRAM` is `vscode` or `NOTMUX=true`. Run `NOTMUX=true alacritty` to open a plain shell. Alternatively, `touch /tmp/.notmux` sets the flag for the next interactive Bash process that reads this config and consumes the file.

### Keybindings

Press the prefix, release it, then press the key. New panes inherit the current pane’s working directory.

| After `Ctrl+a` | Action |
| --- | --- |
| `\|` | Split side by side. |
| `-` | Split above and below. |
| `H` / `J` / `K` / `L` | Focus the pane to the left, below, above or right. |
| `l` (lowercase L) | Return to the last window. |
| `P` | Open a centered floating pane at 60% of the window width and height. This binding uses `new-pane` on tmux 3.8. |
| `[` | Enter vi copy mode. Use `Space` to start a selection, `y` to copy and keep the selection, `Enter` to copy and exit or `q` to quit. |

### Config Layout & Theming

[`tmux.conf`](.config/tmux/tmux.conf) enables mouse selection, resizing and scrolling. The status bar is at the top with the session name, windows, pane title, battery and clock. [`battery`](.config/tmux/battery) prints a Nerd Font icon for the charge level, followed by a lightning bolt when plugged in and red at 10% or below when discharging. It prints nothing without a battery. One line is active by default. To show the configured pane sizes and active pane on a second line, add `set -g status 2` to `~/.tmux.local.conf`.

* The terminal title shows the pane title, window name and session name. Escape time is 5 ms. Extended keys use CSI u encoding and terminal escape passthrough is enabled.
* [`tmux.dark.conf`](.config/tmux/tmux.dark.conf) and [`tmux.light.conf`](.config/tmux/tmux.light.conf) set the window colors. Startup reads the [desktop mode](#desktop-lightdark-switching) or falls back to the clock. `theme-switch` reloads colors in the default server.
* The `tmuxt2` Bash alias starts an independent server on the `syed-f2` socket with [`tmux.2.conf`](.config/tmux/tmux.2.conf) and prefix `Ctrl+Space`. It has its own status style.
* `tmux.default.conf` is a reference file. The main config does not source it.

### Machine-Local Overrides

The main config loads `~/.tmux.local.conf` last if present. Put per-machine overrides or TPM plugins there. If using TPM, keep its `run` command last.

```tmux
set -g @plugin 'tmux-plugins/tpm'
set -g @plugin 'tmux-plugins/tmux-sensible'
set -g @plugin 'nordtheme/tmux'
run '~/.tmux/plugins/tpm/tpm'
```

Reload the main config in a running server with `tmux source-file ~/.config/tmux/tmux.conf`.
