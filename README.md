# Syed's Dotfiles

[![Neovim setup showing the mini.files explorer, inline color previews, split editing, floating editor, inline Git blame, AI selection transform, definition preview, and a labeled statusline with mode, Git branch, diff summary, LSP clients, file path, file type, encoding, line endings, buffer size, and line:column](docs/images/neovim-overview.png)](docs/images/neovim-overview.png)

## Setup

Clone the repo to `~/dotfiles` and link it into the home directory with GNU Stow, which links everything except what `.stow-local-ignore` lists (this README, `docs/`, `etc/`, `.config/vim`, `*bak`/`*old` backups).

Create these directories first. Where a directory doesn't exist yet, stow links the whole directory instead of the files in it, and anything that later writes there (`systemctl enable`, Cinnamon's applets and startup settings, GTK's bookmarks, `go install`, clipmenu's install) would write into the repo. Ignoring files in `.stow-local-ignore` can't prevent this: stow still links a parent directory that doesn't exist.

```sh
sudo apt install git stow
mkdir -p ~/.local/bin ~/.local/lib ~/.local/share/applications ~/.local/share/backgrounds \
  ~/.local/share/cinnamon/applets ~/.config/systemd/user ~/.config/gtk-3.0 ~/.config/autostart \
  ~/.config/dunst
git clone --branch i3 git@github.com:furquan-lp/dotfiles.git ~/dotfiles
cd ~/dotfiles && stow .
```

Then: install the [system files](#system-files), set up the [i3 session](#i3-session), [light/dark switching](#desktop-lightdark-switching), the [wallpaper](#wallpaper-bitday), [rofi](#rofi-launcher) and [clipmenu](#clipboard-history-clipmenu).

## My Neovim Cheatsheet

**Leader Key:** `,`

### Profiles

The default `nvim` command loads the full editing profile with plugins, LSP, Telescope, completion, formatting, git signs, UI helpers, and per-project sessions.

Use the minimal profile when you want a calmer editor with the shared core settings but without plugin-backed features, Lazy startup, or per-project session save/restore:

```sh
NVIM_MINIMAL=1 nvim
nvi
svim /etc/some-file
```

`svim` uses `sudoedit` with `$HOME/.local/bin/nvim`, so Neovim runs as your user while `sudoedit` writes the file back with elevated permissions.

Git is configured to use the same minimal profile for commit messages:

```ini
[core]
	editor = env NVIM_MINIMAL=1 nvim
```

### Sessions (Full Profile)

Launching a bare `nvim` in a project directory restores that project's session. Sessions are stored centrally in `~/.local/share/nvim/sessions/`, keyed by the project path.

* Saving is "last quit wins": every run — bare or with file arguments — saves the session on exit. The exception: while an instance is running in a project, it owns the session (via a `.lock` file holding its PID; stale locks from crashes are taken over), and one-off `nvim file` windows opened alongside it don't save on exit.
* Opening specific files (`nvim path/to/file` or `nvim .`) never *restores* the session — restore only happens on a bare `nvim`.
* Piping stdin skips sessions entirely, and no sessions are saved for `$HOME` itself.
* Empty sessions are never saved: quitting a blank editor (or one holding only terminal buffers) doesn't overwrite the project's session, and a session file without buffers is treated as absent (it doesn't block seeding and won't restore a blank editor).
* Legacy `<project>/.nvim/session.vim` files migrate automatically on a bare `nvim`: the old session is loaded once if no central session with buffers exists yet (otherwise the central one wins), then deleted either way (the `.nvim` directory is removed if that leaves it empty).

### Colorschemes

The theme is picked automatically at startup:

* On a Mac (treated as the work machine): `nord`.
* Otherwise, `lua/theme.lua` follows `theme-switch` (see [Desktop light/dark switching](#desktop-lightdark-switching)) through its mode file, `~/.local/state/theme-switch/mode`: `kanagawa-wave` when dark, `gruvbox` (light) when light. Running instances switch live; a colorscheme you picked by hand with `:colorscheme` is left alone. Without the file it falls back to the time of day: dark after 6pm and before 6am.
* Minimal profile: the built-in `default` scheme with a transparent background, so the terminal's background shows through.

### Automatic Behaviors

* **Treesitter folding (full profile)**: `foldmethod=expr` with the treesitter fold expression; all folds start open (`foldlevel=99`).
* **Cursor position restore**: reopening a file jumps to the last cursor position (skipped for git commit/rebase buffers).
* **Yank highlight**: yanked text flashes briefly.
* **Visual selection → `*` register (non-work machines)**: the visual selection is synced to the `*` register after 200ms of no cursor movement, approximating `clipboard=autoselect`.
* **LSP reference highlight (full profile)**: resting the cursor on a symbol highlights its other references in the buffer; moving the cursor clears them.

---

### **General & Editor**

| Keymap | Mode(s) | Description |
| --- | --- | --- |
| `<Esc>` | Normal | Clears search highlighting. |
| `<C-h>` | Normal | Move focus to the left window. |
| `<C-l>` | Normal | Move focus to the right window. |
| `<C-j>` | Normal | Move focus to the lower window. |
| `<C-k>` | Normal | Move focus to the upper window. |
| `<leader>c` | Normal | Full profile: toggle treesitter context between compact (one line per scope) and full multiline. |

---

### **Buffers & Files**

| Keymap | Mode(s) | Description |
| --- | --- | --- |
| `<leader><TAB>` | Normal | Full profile: go to the next buffer and show a floating buffer-list preview (auto-closes after 500ms). |
| `<S-TAB>` | Normal | Full profile: go to the previous buffer and show the floating buffer-list preview. |

The `<leader><TAB>` / `<S-TAB>` switcher (and its preview list) skips buffers already visible in another window of the current tab. The current buffer is always shown in the preview so you know where you are.

| Keymap | Mode(s) | Description |
| --- | --- | --- |
| `<leader>l` | Normal | Full profile: switch to the **l**ast buffer (most recently visited). |
| `<leader>bd` | Normal | Close all other buffers, keeping only the current one. |
| `<leader>E` | Normal | Full profile: toggle the `mini.files` file explorer. |
| `<leader>yp` | Normal | Copy the current file's **relative path** to the system clipboard. |

Inside the `mini.files` explorer:

| Keymap | Description |
| --- | --- |
| `<C-x>` | Open the entry in a horizontal split. |
| `<C-v>` | Open the entry in a vertical split. |
| `<C-t>` | Open the entry in a new tab. |
| `<C-f>` | Open the entry in a centered floating window (closes the explorer). |

---

### **Terminal**

| Keymap | Mode(s) | Description |
| --- | --- | --- |
| `<Esc><Esc>` | Terminal | Exit terminal mode and return to Normal mode. |
| `<leader>tv` | Normal | Full profile: toggle a terminal in a vertical split. |
| `<leader>tf` | Normal | Full profile: toggle a terminal in a centered floating window. |

---

### **Search (Telescope, Full Profile)**

| Keymap | Mode(s) | Description |
| --- | --- | --- |
| `<leader>sf` | Normal | **S**earch **F**iles (includes hidden files, respects .gitignore). |
| `<leader>sg` | Normal | **S**earch by **G**rep (live grep) in your project. |
| `<leader>sw` | Normal | **S**earch for the current **W**ord under the cursor. |
| `<leader>s/` | Normal | **S**earch by Grep in currently open files. |
| `<leader>sp` | Normal | **S**earch in a chosen **P**ath (live grep in a specified directory). |
| `<leader>/` | Normal | Fuzzily search within the current buffer. |
| `<leader>sh` | Normal | **S**earch **H**elp tags. |
| `<leader>sk` | Normal | **S**earch **K**eymaps. |
| `<leader>sd` | Normal | **S**earch **D**iagnostics (LSP errors, warnings). |
| `<leader>ss` | Normal | **S**earch **S**elect a Telescope picker. |
| `<leader>sr` | Normal | **S**earch **R**esume last Telescope search. |
| `<leader>s.` | Normal | **S**earch **R**ecent files (oldfiles). |
| `<leader>sn` | Normal | **S**earch **N**eovim config files. |
| `<leader><leader>` | Normal | Find existing buffers. In the picker, `<C-d>` (insert mode) or `dd` (normal mode) deletes the selected buffer. |

Inside any picker, `<C-x>` / `<C-v>` / `<C-t>` (Telescope defaults) open the selection in a horizontal split, vertical split, or new tab, and `<C-f>` opens it in a centered floating window (entries without a file path fall back to the default action).

---

### **Editing & Text Objects (Full Profile)**

These actions come from `mini.nvim`.

| Keymap | Mode(s) | Description |
| --- | --- | --- |
| **Commenting** (`mini.comment`) |
| `gcc` | Normal | Toggles the comment state for the current line. |
| `gc` | Normal / Visual | Toggles comments for the motion or visual selection (e.g., `gcip` for inner paragraph). |
| **Surrounding** (`mini.surround`) |
| `sa<char>` | Normal / Visual | **A**dd **s**urrounding `<char>` (e.g., `saw"` adds quotes around a word). |
| `sd<char>` | Normal | **D**elete **s**urrounding `<char>` (e.g., `sd"` deletes surrounding quotes). |
| `sr<from><to>` | Normal | **R**eplace **s**urrounding `<from>` char with `<to>` char (e.g., `sr'"` replaces single quotes with double). |

---

### **LSP (Language Server Protocol, Full Profile)**

These keymaps are available when an LSP server is attached to a buffer. The `g` prefix is for "goto", and `gr` is a common convention.

| Keymap | Mode(s) | Description |
| --- | --- | --- |
| `grn` | Normal | **R**e**n**ame the symbol under the cursor. |
| `gra` | Normal / Visual | Trigger a code **A**ction. |
| `grr` | Normal | Go to **R**eferences (via Telescope). |
| `gri` | Normal | Go to **I**mplementation (via Telescope). |
| `grd` | Normal | Go to **D**efinition (via Telescope). |
| `grv` | Normal | Go to Definition in a **v**ertical split. |
| `grx` | Normal | Go to Definition in a horizontal split. |
| `grp` | Normal | **P**eek the definition in a small float at the cursor; leaving the float (window nav, `:q`) closes it. |
| `grD` | Normal | Go to **D**eclaration. |
| `grt` | Normal | Go to **T**ype **D**efinition (via Telescope). |
| `gO` | Normal | Show d**O**cument symbols (via Telescope). |
| `gW` | Normal | Show **W**orkspace symbols (via Telescope). |

---

### **Diagnostics**

| Keymap | Mode(s) | Description |
| --- | --- | --- |
| `[d` | Normal | Go to the previous diagnostic message. |
| `]d` | Normal | Go to the next diagnostic message. |
| `<leader>e` | Normal | Show diagnostic **E**rror messages in a floating window. |
| `<leader>q` | Normal | Open diagnostics in the location list. |
| `<leader>sd` | Normal | Full profile: [Telescope] **S**earch **D**iagnostics. |

---

### **Autocompletion (`blink.cmp` with super-tab preset, Full Profile)**

These keymaps are active in **Insert Mode** when the completion menu is visible.

| Keymap | Mode | Description |
| --- | --- | --- |
| `<Tab>` | Insert | Accept the selected item / If a snippet is active, move to the next placeholder. |
| `<S-Tab>` | Insert | If a snippet is active, move to the previous placeholder. |
| `<C-Space>` | Insert | Manually open the completion menu, or the docs if the menu is already open. |
| `<C-e>` | Insert | Hide the completion menu. |
| `<C-n>` / `<Down>` | Insert | Select the next item in the menu. |
| `<C-p>` / `<Up>` | Insert | Select the previous item in the menu. |
| `<C-k>` | Insert | Toggle signature help window. |

---

### **AI Ghost Completions (Full Profile)**

Debounced (400ms) ghost-text suggestions at the cursor, with pluggable backends. **Off by default**: turn it on with `<leader>ta`.

*   **`deepseek`** (default) — DeepSeek V4 Flash through its native fill-in-the-middle endpoint (`api.deepseek.com/beta`, prompt+suffix); one streaming `curl` per request, cancelled the moment you keep typing.
*   **`mistral`** — Codestral 2508 through Mistral's FIM endpoint. Currently on a free-tier key, so rate limits (~1 req/s) apply; the debounce keeps usage mostly under them and throttled requests are silently dropped.
*   **`qwen`** (experimental) — Qwen3-Coder 480B via OpenRouter's raw completions route, hand-building the `<|fim_prefix|>…<|fim_suffix|>…<|fim_middle|>` prompt and pinned to DeepInfra (the one provider verified to pass FIM tokens through untemplated). The model over-generates past the join point; the shared overlap trimming cleans that up.
*   **`claude`** — a persistent `claude -p` worker (Haiku, thinking disabled) prompting a chat model with the buffer split at a `<CURSOR>` marker; recycled every 25 completions.

The HTTP backends read API keys from `~/.config/llm/secrets/{deepseek,mistral-free,openrouter}`. If the configured backend can't run (missing key file / missing `claude` binary), the module falls back to `claude`, or silently stays off. Switch at runtime with `:ClaudeCompleteBackend {deepseek|mistral|qwen|claude}`.

Suggestions stream in as dimmed virtual text; typing, moving the cursor, or leaving insert mode dismisses them. Suggestions are kept minimal: output is capped at 160 tokens, cut at the first double blank line, and any part that would duplicate code already below the cursor is trimmed away.

| Keymap | Mode(s) | Description |
| --- | --- | --- |
| `<C-l>` | Insert | Accept the current ghost suggestion. |
| `<leader>ta` | Normal | **T**oggle **A**utocomplete on/off (also `:ClaudeCompleteToggle`). |

---

### **AI Selection Transform (OpenRouter)**

Cursor-style "Cmd-K": select lines in visual mode, describe the change in a small floating prompt, and the selection is rewritten in place by GPT-5.6 Luna with reasoning off. Selections operate on whole lines. The whole file is sent as context, so edits that depend on definitions far from the selection work; past ~48 KB it's trimmed to a window around the selection. The result is applied as a single undo step — `u` reverts it — and is discarded (with a notice) if the buffer changed while the model was working.

| Keymap | Mode(s) | Description |
| --- | --- | --- |
| `<leader>ai` | Visual | Open the **AI** transform prompt for the selected lines. |
| `<CR>` / `<Esc>` | Prompt float | Submit the instruction / cancel. |

---

### **Formatting (`conform.nvim`, Full Profile)**

Buffers are also formatted automatically on save (1s timeout, falling back to the LSP formatter), except C, C++ and Java files.

| Keymap | Mode(s) | Description |
| --- | --- | --- |
| `<leader>f` | Normal / Visual | **F**ormat the buffer or selection. |

---

### **Git (`gitsigns.nvim`, Full Profile)**

Current-line git blame annotations are enabled by default (1s delay, end of line).

| Command/Key | Mode(s) | Description |
| --- | --- | --- |
| `<leader>gb` | Normal | Show a detailed git blame popup for the current line. |
| `<leader>gd` | Normal | Preview the current git hunk in a floating window. |
| `:Gitsigns toggle_current_line_blame` | Command | Toggle the git blame annotation for the current line. |
| `:Gitsigns nav_hunk next` / `:Gitsigns nav_hunk prev` | Command | Jump between hunks (no keymaps are configured for hunk navigation). |

---

### **Java**

| Keymap | Mode(s) | Description |
| --- | --- | --- |
| `<leader>r` | Normal | Save and run the current file in a terminal split: the project's `run` script if one exists in a parent directory, otherwise `java File.java`. |

---

### **Plugin-Provided Features (No Keymaps, Full Profile)**

*   **guess-indent.nvim**: Automatically detects and sets indentation settings per file.
*   **mini.indentscope**: Provides visual guides for indentation levels.
*   **mini.trailspace**: Highlights trailing whitespace. Removal is left to the formatter, which runs on save; `:lua MiniTrailspace.trim()` is available for manual cleanup.
*   **mini.statusline**: Provides a lightweight, informative statusline (with `LINE:COLUMN` location).
*   **mini.clue**: Shows helpful keybinding hints for common prefixes like `<leader>`, `g`, `z`, etc.
*   **mini.git**: Lightweight git integration (the `:Git` command and git data for other modules; signs still come from `gitsigns.nvim`).
*   **fidget.nvim**: Shows LSP progress/status updates in the bottom-right corner.
*   **hardtime.nvim**: Encourages you to use more efficient movement keys.
*   **smear-cursor.nvim**: Adds a smooth, "smearing" animation to your cursor movement.
*   **nvim-treesitter-context**: Shows the current code context (e.g., function/class) at the top of the window. Defaults to one line per scope level; use `<leader>c` to toggle full multiline context.
*   **nvim-colorizer.lua**: Highlights color codes (like hex / rgb) with their actual colors in the buffer.

## System Files

`etc/` holds configuration for system paths, laid out as under `/etc`. Stow ignores it: these are root-owned copies, not links into the home directory.

* **`etc/systemd/logind.conf.d/power-key.conf`** makes the power button suspend instead of powering off (logind's default). Cinnamon handles the button itself, so this only matters in i3.
* **`etc/X11/xorg.conf.d/50-touchpad.conf`** turns on tap-to-click, tap-and-drag, natural scrolling and disable-while-typing for every X session. Cinnamon sets these itself, but libinput's defaults have tapping and natural scrolling off, so without this file they're off in i3. The `50-` prefix makes it load after the stock `/usr/share/X11/xorg.conf.d/40-libinput.conf`.
* **`etc/UPower/UPower.conf.d/60-battery-low.conf`** sets UPower's low-battery level to 10% (UPower's default is 20%), the level poweralertd warns at in i3. Critical (5%) and the action threshold (2%) keep their defaults. Check the effective action with `upower -d`. This laptop reports `PowerOff` at the action threshold, so save work before then.

Install them, and again after changing them here:

```sh
cd ~/dotfiles
sudo install -Dm644 etc/systemd/logind.conf.d/power-key.conf /etc/systemd/logind.conf.d/power-key.conf
sudo install -Dm644 etc/X11/xorg.conf.d/50-touchpad.conf /etc/X11/xorg.conf.d/50-touchpad.conf
sudo install -Dm644 etc/UPower/UPower.conf.d/60-battery-low.conf /etc/UPower/UPower.conf.d/60-battery-low.conf
sudo systemctl restart upower
```

The touchpad file applies from the next login. Reboot for the power-key file: restarting `systemd-logind` in a running session can end it.

In i3, logind also handles the lid (`HandleLidSwitch=suspend`, its default; Cinnamon's `csd-power` does it there). logind ignores the lid for 30 seconds after boot, resume or a display change (`HoldoffTimeoutSec`), so closing it right after a resume does nothing.

## i3 Session

This setup adds an i3 X11 session alongside Cinnamon on Debian testing. It assumes a working Cinnamon desktop, LightDM, a systemd user session, and either PipeWire with `pipewire-pulse` or PulseAudio. Select i3 in LightDM after setting up the services, themes, wallpaper and clipboard.

```sh
sudo apt install i3 i3lock i3status suckless-tools dex snixembed xss-lock picom xwallpaper imagemagick \
  xsettingsd xdg-desktop-portal-gtk mate-polkit xcape xautolock upower poweralertd brightnessctl \
  playerctl dunst pulseaudio-utils util-linux network-manager network-manager-applet nm-connection-editor \
  python3-gi gir1.2-glib-2.0 gir1.2-nm-1.0 bluez blueman rofi alacritty xsel cinnamon-settings-daemon \
  dbus-bin libglib2.0-bin x11-utils x11-xserver-utils x11-xkb-utils procps psmisc fonts-noto-core \
  fontconfig breeze-cursor-theme qt5-gtk-platformtheme qt6-gtk-platformtheme
```

* Install the `DroidSansM Nerd Font` and `DroidSansM Nerd Font Propo` OTF files from the DroidSansMono Nerd Fonts package in `~/.local/share/fonts/` and run `fc-cache -f`. Alacritty uses the regular font and i3bar uses Propo for icons. The GTK and icon themes are listed under [Desktop Light/Dark Switching](#desktop-lightdark-switching).
* `pulseaudio-utils` provides `pactl` for volume and microphone controls. `dunst` provides `dunstify` and `dunstctl`. The wallpaper uses `magick` (ImageMagick 7) and `xev` (x11-utils). Build [clipmenu](#clipboard-history-clipmenu) separately.
* `dex` starts `mate-polkit` for admin password prompts along with the other XDG autostart entries. **`i3-nm-applet.service`** runs NetworkManager's authentication agent for saved networks and VPNs. Its private GSettings under `$XDG_RUNTIME_DIR/i3-nm-applet` hide the icon and suppress duplicate Wi-Fi notifications without changing Cinnamon's preferences. The `nm-applet.desktop` override keeps dex from launching a second copy. Super+Shift+n still opens rofi.

### Session services

* At login, i3 runs **`i3-session`** once. It exports the display and desktop environment to systemd and D-Bus, starts the lock watcher and **`i3-session.target`**, then runs XDG autostart entries with `dex` once the snixembed tray watcher is ready.
* Both desktop targets request `graphical-session.target`, which starts clipmenud, theme-switch and bitday-resume-watch. On exit, `i3-session` stops only `i3-session.target` and its services, including poweralertd. Systemd stops the shared target when nothing needs it. An in-place i3 restart keeps the session running.
* A user's concurrent desktops still share the systemd environment and D-Bus. Cinnamon explicitly stops the shared target on exit, which can interrupt shared services and poweralertd. The i3 lock watcher and other i3-only units stay up. Separate logins are preferable.

Enable the i3-only units once:

```sh
systemctl --user daemon-reload
systemctl --user enable picom.service xsettingsd.service snixembed.service csd-clipboard.service i3-focus-last.service i3-nm-applet.service bitday-wallpaper.service battery-idle-suspend.service
systemctl --user add-wants i3-session.target poweralertd.service
```

poweralertd's packaged unit is `WantedBy=graphical-session.target`, so a plain `enable` would also run it under Cinnamon, which has its own battery warnings.

### Installation checks

Run `docs/tests/i3-install` from the checkout for a clean Stow test, desktop file validation and dry runs of the i3 and Cinnamon autostart filters. It needs `desktop-file-utils` and the packages above. The validator flags `i3` as unregistered. The test accepts only that diagnostic because LightDM uses the literal name `i3` here. It checks that each session sees its own four launchers.

`docs/tests/i3-session` checks both logout orders using temporary units in the user manager. `docs/tests/i3-power` uses mock supplies and skips real suspend. `docs/tests/i3-tray` needs `python3-dbus` and uses a private bus. `docs/tests/i3-display` needs `xvfb` and `xauth` and checks both palettes and a virtual display resize.

### Config

**`.config/i3/config`** is the stock i3 config with these changes:

* **Keys:** Win is `$mod`. Focus and move use `h j k l` like tmux and Neovim (stock i3 uses `j k l ;`), so split-horizontal is `$mod+b`. `$mod+space` opens rofi's window list, so the tiled/floating focus toggle is `$mod+t`. `$mod+Return` opens Alacritty, and rofi has `$mod+d` and a tap of Super (see [Rofi Launcher](#rofi-launcher)). Volume (5% steps, capped at 100%), mic mute, brightness (`brightnessctl`) and media keys (`playerctl`) go through **`osd`** (`.local/bin/`), which makes the change and shows the result in a dunst popup: a Nerd Font glyph, the level and a progress bar, or the track's title and artist. Each kind has its own dunst stack tag, so repeated presses update one popup, and dunstrc's `[osd]` rule keeps them single-line, brief (1.5s) and out of the history. Glyphs rather than icons, since Flat Remix's volume icons are white and its brightness icons dark, so one or the other is faint in each mode.
* **Hardware feedback:** `osd` uses `flock` to serialize repeated presses for each control. Volume up and down use `pactl` to scale the channels together, with the loudest channel setting the displayed level and the 100% limit. Raising volume also unmutes after a successful change. If the device or readback fails, the popup reports an error. Playback keys use the first player listed by `playerctl` for the action and all follow-up queries. The popup waits briefly for updated metadata, falling back to the action or playback state. Long titles are ellipsized. Run `docs/tests/i3-osd` to test simulated device and player failures.
* **Windows:** no title bars (tabbed and stacked containers still show titles, as tabs). A 1px border in a muted blue (Kanagawa's `#2d4f67`, rofi's selection colour; Gruvbox's `#458588` in light mode) marks the focused window, like tmux's active pane; other windows' borders are the bar's shade (`#16161d` / `#ebdbb2`), a quiet divider. A window alone on its workspace has no border, and floating windows have none, only picom's shadow. Focus doesn't follow the mouse: it moves with the keyboard or a click.
* **`$mod+Tab`** toggles between recently focused windows on the current workspace, including floating windows. **`i3-focus-last.service`** tracks window focus events and responds to the `nop focus-last` binding over i3 IPC. After Super+A it treats the parent's most recently focused child as current. When the helper reconnects after an i3 restart, it uses the tree's focus order until it has new events. i3 records focus among siblings, so a deeply nested layout may only approximate the old order. Run `docs/tests/i3-focus` on a system with Xvfb, xauth, xdotool and xmessage to exercise this in a private session.
* **Bar:** read-only, hidden until Win is held, like an auto-hiding panel (i3bar can't reveal on mouse hover). Opaque, 11pt: with `i3bar --transparency`, tray icons (old XEmbed protocol) draw opaque squares on the bar. **`.config/i3status/config`** shows Wi-Fi, volume, battery (percent of the last full charge, with time left) and the date; the icons are Nerd Font glyphs, since i3bar only draws text, from `DroidSansM Nerd Font Propo` as the bar's fallback font. The tray, on the primary screen, shows what's running. Volume is read from ALSA's `default` device: i3status' `pulse` device reads "muted 0%" here.
* **Colours** follow light/dark: the config reads them from X resources (`set_from_resource`, Kanagawa as the defaults), and `theme-switch` merges **`.config/i3/kanagawa.Xresources`** or **`gruvbox-light.Xresources`** and reloads i3, which takes a few ms and leaves windows alone.
* **Qt apps** (OpenSnitch) use Qt's GTK3 theme plugin (`qt5-gtk-platformtheme`, `qt6-gtk-platformtheme`), so they match GTK apps: **`.xsessionrc`**, which Debian's Xsession sources at every login, sets `QT_QPA_PLATFORMTHEME=gtk3` in i3 sessions. Under Cinnamon Qt picks the plugin itself; in i3 it doesn't recognise the desktop and falls back to its Fusion style.
* **Locking:** `i3-session` starts `i3-lock@<logind session ID>.service` directly on login. No separate enable step is needed. The unit runs `xss-lock` for that session, restarts it if it exits and stops with `i3-session.target`. If the watcher crashes during a lock, systemd lets the locker finish before restarting the watcher. If the unit cannot be started, the session script falls back to running the watcher directly.
* **`.local/bin/i3-lock`** handles manual lock, suspend and 15 minutes of inactivity (`xset s 900`). It dismisses rofi on the same user's display so i3lock can grab the keyboard and pointer. It passes the sleep inhibitor to i3lock and retries failed locker processes. The inhibitor delays suspend for a limited time, so a persistent grab or failed locker can still prevent locking in time. The screen turns off after 16 minutes idle. The lid and power button use logind (see [System Files](#system-files)).
* **Startup:** `i3-session` (which also runs `dex` for XDG autostart entries), key repeat of 500ms delay / 30ms interval (`xset r rate 500 33`, as in Cinnamon), the keyboard layout (`setxkbmap -layout us -option lv3:ralt_switch,rupeesign:4`: US with Right Alt as AltGr and AltGr+4 typing ₹, which is all Cinnamon's second layout, English (India, with rupee), adds, so i3 needs no layout switching), and `xcape`, which turns a tap of Super into `Super+d`. `exec` lines only run at login, not on `$mod+Shift+r`.

To check locking in an i3 terminal, run `systemctl --user status "i3-lock@$XDG_SESSION_ID.service"` and `systemd-inhibit --list`. Expect one xss-lock sleep inhibitor for the session. Run `docs/tests/i3-lock` to exercise the launcher, clipboard and scan menus on a private X server (requires `xvfb`, `xauth` and `x11-utils`).

### Compositor (picom)

**`picom.service`** runs picom with **`.config/picom/picom.conf`**: the GLX backend (picom 13 won't start without one set) with vsync, soft shadows, quick fades, and a frosted blur behind translucent windows such as rofi's 75% panel. Opaque windows look the same with or without blur. Rules adjust some windows:

* No shadow on i3bar, fullscreen windows, windows hidden in tabbed or stacked containers, and GTK apps with client-side decorations (they draw their own).
* Menus and tooltips don't fade in, since picom fades every window otherwise; instant menus feel snappier. Menus aren't blurred either (they're opaque).
* GTK menus are rounded by picom at Orchis' 9px. i3 doesn't support `_GTK_FRAME_EXTENTS`, so GTK draws its menus without the transparent margin it uses under Cinnamon, and the theme's rounded corners come out black.
* rofi's window is rounded by picom at 12px, the radius its theme draws (`compact.rasi`), so the blur behind it and its shadow follow the curve; otherwise each corner shows a square of blurred background.
* Firefox's menus and panels get no shadow or blur from picom: they draw their own inside a transparent margin, which picom would otherwise shadow and blur as a box.

**`.config/autostart/picom.desktop`** hides picom's XDG autostart entry (`Hidden=true`). Cinnamon would otherwise start picom too, alongside Muffin, its own compositor.

### Notifications (dunst)

Under i3, notifications come from dunst, which D-Bus starts on the first one (Cinnamon shows its own). **`.config/dunst/dunstrc`** sets the look and behaviour: top-right on the focused monitor, separate boxes with 9px rounded corners (picom rounds their shadows to match), Noto Sans 10, icons on the left, a progress bar for notifications that send a value, and timeouts of 5s (low), 8s (normal) and none for critical. Click runs the notification's default action and closes it, right click closes it, middle click closes all.

Colours and icons follow light/dark: `theme-switch` writes `~/.config/dunst/dunstrc.d/50-theme.conf` from **`kanagawa.conf`** or **`gruvbox-light.conf`** (the frame is the focus border's colour, red when critical) plus its icon theme and the full path of `rofi-dmenu` for the actions menu, then runs `dunstctl reload`. `~/.config/dunst` is a real directory (see [Setup](#setup)), so the generated file stays out of the repo. Flat Remix's large status icons (volume and the like) are white in both of its variants, so those few are faint on the light background; app icons and the Wi-Fi and Bluetooth ones read fine.

| Key | Action |
| --- | --- |
| `Super+n` | Close the newest notification |
| `Super+Ctrl+n` | Close all |
| ``Super+` `` | Bring back the last closed one (history) |
| ``Super+Shift+` `` | The newest one's actions (e.g. Open), in rofi |

`rofi-wifi` and `rofi-bluetooth` send theirs over D-Bus directly, as `notify-send` would (`libnotify-bin` isn't installed).

### Battery

* **poweralertd** (Debian's package and user service) shows UPower's low (10%) and critical (5%) battery warnings, and plugging or unplugging the charger, as notifications.
* **`battery-idle-suspend.service`** runs `xautolock -time 60 -detectsleep`, which runs **`battery-idle-suspend`** (`.local/bin/`) after an hour idle. It requires a discharging system battery and no online external supply, including USB-C, USB PD and wireless chargers. Peripheral batteries are ignored. Unknown power states skip suspend. xautolock fires once per idle stretch: idle on AC at the hour mark and then unplugged suspends only after the next idle hour.

## Desktop Light/Dark Switching

**`theme-switch [auto|light|dark]`** (`.local/bin/`) switches the whole desktop, in Cinnamon and i3 alike. `auto` means dark from 18:00 to 06:00. **`theme-switch.timer`** runs it at 06:00 and 18:00 (missed runs catch up after suspend or boot), and **`theme-switch.service`** at login, so a manual `theme-switch dark` holds until the next 06:00 or 18:00. It sets:

* **Dark-mode flag:** the freedesktop portal's `org.freedesktop.appearance color-scheme`, which libadwaita apps and browsers follow live. Cinnamon's portal (xapp) serves it from `org.x.apps.portal color-scheme`, and i3's (GTK) from `org.gnome.desktop.interface color-scheme`; `theme-switch` sets both. Use `theme-switch` rather than Cinnamon's Dark mode setting, which only sets the first.
* **Mode file:** `dark` or `light` in `~/.local/state/theme-switch/mode`, which Neovim, rofi and tmux read instead of asking `gsettings`.
* **GTK3 theme** (`Orchis-Compact` / `Orchis-Dark-Compact`) and **icon theme** (`Flat-Remix-Black-Light` / `Flat-Remix-Grey-Dark`; the light one's tray icons are dark, to suit i3's light bar, so they're faint on Cinnamon's panel, which stays dark: `Flat-Remix-Black-Light-darkPanel` is the variant for that), in both `org.cinnamon.desktop.interface` and `org.gnome.desktop.interface`.
* **Cinnamon desktop theme** (the same Orchis names; the light one needs `orchis-cinnamon-fix`).
* **xsettingsd** (i3): writes `~/.local/state/theme-switch/xsettingsd.conf`, **`.config/xsettingsd/base.conf`** plus the two themes, and reloads **`xsettingsd.service`**, which serves it to running GTK apps (Cinnamon's `csd-xsettings` does this there).
* **GTK4:** `gtk-interface-color-scheme` in `~/.config/gtk-4.0/settings.ini`, for plain GTK4 apps, which on X11 only read it at launch.
* **i3** window border and bar colours (see [Config](#config)).
* **Alacritty and tmux** colours (see below).

Nothing in it checks which desktop is running: the settings for the other one are harmless.

**`.config/xdg-desktop-portal/i3-portals.conf`** picks the GTK portal backend for i3. It declares `UseIn=gnome`, so without this file i3 gets no backend and apps see no dark-mode preference.

**`base.conf`** and **`.Xresources`** (for non-GTK apps: Alacritty, rofi, XTerm) give i3 the font rendering, cursor (`breeze_cursors`, 24) and DPI that Cinnamon publishes: 105.6, which is Cinnamon's text scaling of 1.1. Edit `base.conf`, then rerun `theme-switch`.

Theme helpers (rerun them after updating Orchis or Cinnamon):

* **`orchis-adw-combine`** builds `~/.config/gtk-4.0/gtk.css` from the light and dark Orchis libadwaita styles, with the dark half under `@media (prefers-color-scheme: dark)`, so libadwaita apps restyle live. Don't use Orchis' `install.sh -l`: it replaces the file with fixed-variant symlinks.
* **`orchis-cinnamon-fix`** patches the light Orchis Cinnamon themes for Cinnamon 6.6, whose menu, calendar and power applets use style classes Orchis doesn't style ([Orchis#583](https://github.com/vinceliuice/Orchis-theme/issues/583)). For those, Cinnamon falls back to its default stylesheet, which is dark-only: the menu sidebar and highlights come out dark and the calendar and battery text white-on-white. The script appends, between marker comments, the default rules for those classes without their colours (copied from `/usr/share/cinnamon/theme/cinnamon.css` when it runs) plus colours from Orchis' light palette.

**`.config/gtk-3.0/gtk.css`** holds GTK3 overrides: a stronger shadow under the white desktop icon labels (`nemo-desktop`). Orchis replaces Nemo's own label shadow with a faint one that washes out on BitDay's daytime sky.

Setup: run `orchis-adw-combine` and `orchis-cinnamon-fix`, then `systemctl --user enable --now theme-switch.timer theme-switch.service`.

The terminal side:

* **Alacritty** (`.config/alacritty/`): `alacritty.toml` imports `~/.local/state/theme-switch/alacritty.toml`, a link that `theme-switch` points at `themes/kanagawa.toml` or `themes/gruvbox-light.toml`; Alacritty live-reloads every open window when it changes. The Gruvbox theme is the official alacritty-theme one; Kanagawa is kanagawa.nvim's `kanagawa_wave.toml` with the cursor in `#c8c093`.
  * Muffin 6.6.3 doesn't give new Alacritty windows focus on X11 ([linuxmint/muffin#772](https://github.com/linuxmint/muffin/issues/772), fixed upstream after 6.6.3), so `.bashrc` has the window's first shell activate it with `xdotool`. Files opened from Nemo run `alacritty -e nvim` without a shell, so Neovim's `init.lua` does the same. Remove both once Debian's Muffin includes the fix (check with `dpkg-query -W muffin`). They're harmless in i3.
* **tmux**: `tmux.conf` picks its status theme from the mode file at startup (by hour without it), and `theme-switch` re-sources the matching theme file into the default server.
* **XTerm** doesn't follow `theme-switch`: it switches by the clock through `uxterm-setcolor`, which `.bashrc` runs only under XTerm (`$XTERM_VERSION`), using the colour files in `.config/X11/`.

## Wallpaper (BitDay)

The wallpaper follows the time of day through BitDay's 12 images, on a schedule set for Bangalore's daylight, which varies little over the year: sunrise (Mid Morning) by 06:15, the sun on the horizon (Mid Evening) by 17:45, Early Night by 19:00. (The timings that come with BitDay, from [gnome-backgrounds-bitday](https://github.com/ghisvail/gnome-backgrounds-bitday), suit a European summer, with sunset at 20:00.) Each image fades into the next over the 10 minutes before its time.

**`.config/bitday/schedule.sh`** holds the schedule and the fade length for both sessions. After changing it, rerun `bitday-timed-xml` (Cinnamon) and restart `bitday-wallpaper.service` (i3).

**Cinnamon** plays `.local/share/backgrounds/bitday-timed.xml`, a GNOME timed-slideshow XML, natively in `csd-background`.

* **`bitday-timed-xml`** (`.local/bin/`) generates the XML from the schedule, so don't edit the XML. It then makes `csd-background` reload it. It works around a bug in Cinnamon's wallpaper code (`gnome-bg.c` in libcinnamon-desktop): after drawing a slide, it schedules the next redraw a whole slide's duration later rather than at the slide's end, so one slide per image would change the wallpaper up to hours late and almost never draw the fades. So each image is split into 5-minute slides (a change is at most 5 minutes late), and each fade lasts 10 minutes, so a redraw always lands inside it. The lock screen works out the current image itself, so it isn't affected.
* **`bitday-resume-watch.service`** fixes the same lag after a suspend: those timers count only time awake, so after a resume the desktop would keep the image from before the suspend for up to 5 minutes. It runs `.local/bin/bitday-resume-watch`, which waits for logind's `PrepareForSleep(false)` on the system bus and touches the XML's link, which makes `csd-background` reload it (it watches the link itself, not the file it points to). It also runs in i3, where it does nothing useful but no harm.

**i3** has nothing that plays the XML (`csd-background` starts without Cinnamon but never draws), so **`bitday-wallpaper`** (`.local/bin/`), run by **`bitday-wallpaper.service`**, draws the schedule itself. Outside fades it sets the image with `xwallpaper`. During a fade it blends the two images with ImageMagick every 15 seconds and sets the blend, written with fast PNG compression to `$XDG_RUNTIME_DIR` (about 0.17s of CPU per frame, roughly 2 minutes a day). It works out the image from the clock on every pass and never sleeps longer than a minute, so it catches up within a minute of a resume. (wallutils' `settimed` can't replace it: on X11 it needs feh, and its fades are a single 50% blend halfway through.)

A single `xev` process watches RandR events. Changing the output layout or resolution wakes the wallpaper script even outside a fade. It waits for a brief pause in the events before redrawing the current frame.

The images aren't in the repo. On a new machine, download `BitDay-1920x1080.zip` from [bitday.me](https://bitday.me/download/#wallpapers) (use the screen's native resolution: scaling the pixel art blurs it), then:

```sh
mkdir -p ~/Pictures/walls/bitday
unzip -j BitDay-1920x1080.zip '1920x1080/*' -d ~/Pictures/walls/bitday
gsettings set org.cinnamon.desktop.background picture-uri "file://$HOME/.local/share/backgrounds/bitday-timed.xml"
bitday-timed-xml   # if the images aren't in ~/Pictures/walls/bitday, pass their directory
systemctl --user enable --now bitday-resume-watch.service
```

The committed XML has absolute paths under `/home/syedf`; `bitday-timed-xml` rewrites them for the current home directory. `bitday-wallpaper.service` is enabled with the other [i3 units](#session-services).

## Rofi Launcher

Rofi is the application launcher and window switcher in both sessions (it replaces Cinnamon's menu). **`rofi-launcher`** (`.local/bin/`) opens it with a theme that follows the light/dark switch, read from `theme-switch`'s mode file each time: `kanagawa-wave` when dark, rofi's bundled `gruvbox-light` when light. It also makes Super close the menu again, so Super toggles it: `Super_L` in Cinnamon, and `Super+d` in i3, where xcape sends that after the Super press (closing on `Super_L` there would close the menu and reopen it at once). Everything that opens rofi goes through it:

| Key / Action | Opens |
| --- | --- |
| `Super` (also `Super+d` in i3) | Applications (`-show drun`) |
| `Super+Space` | Open windows (`-show window`) |
| `Ctrl+Alt+V` | Clipboard history (see [below](#clipboard-history-clipmenu)) |
| `Super+Shift+t` (i3) | Tray apps' menus (`rofi-tray`) |
| `Super+Shift+n` (i3) | Wi-Fi (`rofi-wifi`) |
| `Super+Shift+b` (i3) | Bluetooth (`rofi-bluetooth`) |
| Panel applet (Debian logo, Cinnamon) | Applications |

* **`.config/rofi/themes/kanagawa-wave.rasi`** applies Alacritty's Kanagawa Wave colours to the bundled Gruvbox theme. **`.config/rofi/themes/compact.rasi`** sets the font, width, row count and spacing for both palettes and all pickers. Both palettes draw the panel at 75% opacity.
* **`rofi-dmenu`** (`.local/bin/`) is `rofi-launcher -dmenu`: themed rofi as a drop-in for `dmenu`, for scripts that pipe in a list and read back the choice. clipmenu uses it as its launcher.
* **`.local/lib/rofi_menu.py`** formats Wi-Fi, Bluetooth and tray entries. It keeps each label and icon on one row and accepts a selection only when rofi exits successfully with one valid index. Password prompts and notifications escape markup in device and network names.
* **`rofi-tray`** (`.local/bin/`, Python with GLib's D-Bus) lists every tray app's menu items in one list, `App  ›  Submenu  ›  Item`, plus an `App  ›  Open` entry (a left click), so the tray never needs the mouse: type e.g. "steam exit". It reads the D-Bus tray protocol (StatusNotifierItem, with menus over `com.canonical.dbusmenu`), which apps only use when a watcher is running at their start; in i3 that's **`snixembed.service`**, which also draws their icons in i3bar's tray. Apps that only speak the old XEmbed protocol aren't listed, since their menus exist only inside the app. snixembed doesn't publish its list of items, so `rofi-tray` asks every bus client at the two paths apps use (`/StatusNotifierItem` and `/org/ayatana/NotificationItem/<id>`), all at once with a 300 ms scan timeout. Apps share a further 600 ms for properties and menus. If a submenu stalls, the first layout stays usable. An app that exits while the menu is open cannot redirect a selection to its replacement.
* **`rofi-wifi`** (`.local/bin/`, Python with libnm) lists actions first, then the connected network and nearby networks by signal. New scan results appear at the bottom. Networks with the same name but different security have separate rows. Before connecting, the menu checks the raw SSID and validates saved profiles against the adapter and access point. It prefers a compatible access point, then the strongest signal. A new personal network prompts for its password in rofi. **More settings** opens `nm-connection-editor` for hidden and enterprise networks. If activation fails, the menu attempts to remove only the newly created profile and reports cleanup errors. **Forget a network** reports success only after NetworkManager confirms deletion. Run `docs/tests/i3-wifi` to exercise these cases with synthetic profiles.
* **`rofi-bluetooth`** (`.local/bin/`, Python over BlueZ's D-Bus API) lists paired devices, connected first, with their icon, state and battery level; picking one connects or disconnects it. Below them: **Scan for new devices** (devices are added to the open menu as they're found, unnamed ones skipped; picking one pairs, trusts and connects it), **Remove a device**, and power. Turning it on lifts an rfkill soft block first, by writing to `/dev/rfkill` as `rfkill unblock bluetooth` does (logind gives the session's user access). Results and errors come as notifications.
  * blueman-applet keeps running as the pairing agent (PIN and confirmation prompts) but without its tray icon: its `StatusIcon` plugin is off. That's stored in dconf, not in this repo; on a new machine run `gsettings set org.blueman.general plugin-list "['!StatusIcon']"`.
* `nm-connection-editor` and `blueman-manager` open as centred floating windows (i3 `for_window` rules).
* **`rofi-menu@syedf`** (`.local/share/cinnamon/applets/`) is a Cinnamon panel button that runs `rofi-launcher -show drun`.
* **`.local/share/applications/rofi-{lock,logout,restart,shutdown}.desktop`** add Lock Screen, Log Out, Restart and Shut Down to the application list in Cinnamon, using Cinnamon's own commands and confirmation dialogs. **`rofi-{lock,logout,restart,shutdown}-i3.desktop`** are the i3 versions: `loginctl lock-session` (which xss-lock answers with i3lock), `i3-msg exit`, `systemctl reboot` and `systemctl poweroff`, the last three behind **`rofi-confirm`** (`.local/bin/`), a No/Yes prompt in rofi. `~/.local/bin` isn't on i3's PATH, so they run it through `sh -c` with `$HOME`. `OnlyShowIn=` makes each session list only its own.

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

[clipmenu](https://github.com/cdown/clipmenu) keeps a history of CLIPBOARD only, meaning explicit copies such as Ctrl+C, `"+y` or Ctrl+Shift+C in terminals. PRIMARY (select, then middle-click) is left completely separate, so Neovim's copies to `"*` and normal selecting never land in the history.

* **`.config/clipmenu/clipmenu.conf`**: `selections clipboard` (don't record PRIMARY), `own_clipboard 0` (history only: clipmenu serving the clipboard itself keeps text alone, which breaks pasting files copied in Nemo; `csd-clipboard` keeps copies instead, below), `deduplicate 1`, `cm_dir ~/.local/state` (keeps the history across reboots, unencrypted on disk: run `clipctl disable` before copying secrets, or remove an entry with `clipdel`), `launcher rofi-dmenu` (the themed rofi menu, see [Rofi Launcher](#rofi-launcher)).
* **`csd-clipboard.service`** (i3) runs Cinnamon's clipboard manager, as Cinnamon itself does: GTK and Qt apps hand it their clipboard, in every format, when they quit, so a copy (a file in Nemo included) still pastes after its app is gone. Programs that don't hand over (`xclip`, for one) lose their copy when they exit; it's still in clipmenu's history.
* **`clipmenu-clip`** (`.local/bin/`) is what **Ctrl+Alt+V** runs. When you pick an entry, clipmenu always puts it into both PRIMARY and CLIPBOARD, with no option to change that, so the wrapper saves PRIMARY and puts it back afterwards (text only). Cancelling the menu leaves everything untouched.
* **Shift+Delete** removes the highlighted history entry and reopens the menu on the same row. **Ctrl+Shift+Delete** opens a confirmation menu with **Cancel** selected. **Clear history and clipboard** clears the active CLIPBOARD selection first, then deletes the history. **Clear history only** keeps the current copy available for pasting. That copy can reappear in history when `clipmenud` restarts. Both choices leave PRIMARY alone.
* **`clipmenu-rofi`** passes the selected numbered line to `clipdelmenu` for single deletion and uses `clipdel -d '^'` for the whole history. Run `docs/tests/i3-menus` to exercise the menus with a temporary clipboard on Xvfb (requires `xvfb`, `xauth`, `x11-utils`, `xdotool` and the installed clipboard tools).
* **`clipmenud.service`** (`.config/systemd/user/`) runs the daemon with the graphical session, in both Cinnamon and i3. `clipctl disable`/`enable` pauses recording, and `clipdel -d <regex>` deletes entries.

For sensitive copies, pause recording before copying, clear CLIPBOARD before enabling it again, and remember that deleting history does not erase other applications' copies. clipmenu's `ignore_window` matches window titles, which can change or belong to the destination app during autofill. No password-manager exclusion is enabled by default.

clipmenu isn't packaged for Debian. On a new machine, build and install it from source into `~/.local` (the build needs `libx11-dev` and `libxfixes-dev`; it needs `rofi` and `xsel` at run time), then run `systemctl --user enable --now clipmenud.service`. If diodon is installed, hide its autostart entry (Startup Applications in Cinnamon) so the two don't fight over the clipboard.

## My Tmux Cheatsheet

**Prefix:** `C-a` (the default `C-b` is unbound; press `C-a C-a` to send a literal `C-a` through)

Every interactive shell in Alacritty or XTerm runs `exec tmux` from `.bashrc`, unless it's already inside tmux or VS Code. To get a plain shell in the next new terminal, `touch /tmp/.notmux` first (or start it with `NOTMUX=true`).

### Config Layout & Theming

The configs live in `.config/tmux/`:

* **`tmux.conf`** — the single main config; everything except the window-status colors lives here (it also sets the base status foreground and the pane-title accent color itself).
* **`tmux.dark.conf`** / **`tmux.light.conf`** — colors-only theme files overriding the window-status styles (Kanagawa dark / Gruvbox light terminals), sourced on top of the main config.
* **`tmux.2.conf`** — a minimal config for a second, nested tmux session: the `tmuxt2` alias in `.bashrc` starts it as a separate server on its own socket (`tmux -L syed-f2`), with prefix `C-space` so it doesn't collide with the outer session's `C-a`.
* **`tmux.default.conf`** — a reference dump of tmux's stock options; not meant to be loaded.

The theme follows `theme-switch` (see [Desktop light/dark switching](#desktop-lightdark-switching)): `tmux.conf` sources the dark or light theme file at startup from its mode file (by hour without it), and `theme-switch` re-sources the matching theme file into the running default-socket server the moment it switches (the nested `tmuxt2` server is not re-themed). Under XTerm, `uxterm-setcolor` also re-sources it, from `.bashrc` on the first new shell after the hour changes.

### Machine-Local Overrides

The main config ends with:

```tmux
source-file -q ~/.tmux.local.conf
```

so each machine can layer its own untracked additions (themes, plugins) on top of the shared base — the `-q` makes the file optional. For example, the work Mac's `~/.tmux.local.conf` loads the nord theme via TPM:

```tmux
set -g @plugin 'tmux-plugins/tpm'
set -g @plugin 'tmux-plugins/tmux-sensible'
set -g @plugin 'nordtheme/tmux'
run '~/.tmux/plugins/tpm/tpm'
```

Keep the `run tpm` line last so plugin theming wins over the base status styling.

### Keybindings

All bindings are behind the prefix. New splits and floating panes open in the current pane's directory.

| Keymap | Description |
| --- | --- |
| `prefix \|` | Split side-by-side (replaces the default `%`). |
| `prefix -` | Split stacked (replaces the default `"`). |
| `prefix H` / `J` / `K` / `L` | Move to the pane left / below / above / right (vi keys, with Shift). |
| `prefix P` | Open a centered 60%×60% native floating pane (tmux 3.8+), with scrollback and normal tmux navigation. |

Copy mode uses **vi keys** (`mode-keys vi`): `prefix [` to enter, then the usual vi motions with `Space` (begin selection), `y` (copy and keep the selection), `Enter` (copy and exit), and `q` (quit).

### Behaviors

* **Mouse on**: click to select panes/windows, drag borders to resize, wheel to scroll.
* **Status bar on top**, with a second status line listing each pane as `index[WxH]` (the active pane is highlighted).
* **Terminal titles** are set to `pane_title window_name session_name`.
* **Escape time is 5ms**, so `Esc` in Neovim doesn't lag.
* **Extended keys** (`extended-keys on`, `extended-keys-format csi-u`), so key combinations such as `Shift+Enter` reach programs inside tmux, and **passthrough** (`allow-passthrough on`), so programs can send escape sequences (images, colours) to the outer terminal.
* The status bar uses the terminal's default background, so the theme's colors show through.
