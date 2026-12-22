# Syed's Dotfiles

[![Neovim setup showing the mini.files explorer, inline color previews, split editing, floating editor, inline Git blame, AI selection transform, definition preview, and a labeled statusline with mode, Git branch, diff summary, LSP clients, file path, file type, encoding, line endings, buffer size, and line:column](docs/images/neovim-overview.png)](docs/images/neovim-overview.png)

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

Debounced (400ms) ghost-text suggestions at the cursor, with pluggable backends:

*   **`deepseek`** (default) — DeepSeek V4 Flash through its native fill-in-the-middle endpoint (`api.deepseek.com/beta`, prompt+suffix); one streaming `curl` per request, cancelled the moment you keep typing.
*   **`mistral`** — Codestral 2508 through Mistral's FIM endpoint. Currently on a free-tier key, so rate limits (~1 req/s) apply; the debounce keeps usage mostly under them and throttled requests are silently dropped.
*   **`qwen`** (experimental) — Qwen3-Coder 480B via OpenRouter's raw completions route, hand-building the `<|fim_prefix|>…<|fim_suffix|>…<|fim_middle|>` prompt and pinned to DeepInfra (the one provider verified to pass FIM tokens through untemplated). The model over-generates past the join point; the shared overlap trimming cleans that up.
*   **`claude`** — the original persistent `claude -p` worker (Haiku, thinking disabled) prompting a chat model with the buffer split at a `<CURSOR>` marker; recycled every 25 completions.

The HTTP backends read API keys from `~/.config/llm/secrets/{deepseek,mistral-free,openrouter}`. If the configured backend can't run (missing key file / missing `claude` binary), the module falls back to `claude`, or silently stays off. Switch at runtime with `:ClaudeCompleteBackend {deepseek|mistral|qwen|claude}`.

Suggestions stream in as dimmed virtual text; typing, moving the cursor, or leaving insert mode dismisses them. Suggestions are kept minimal: output is capped at 160 tokens, cut at the first double blank line, and any part that would duplicate code already below the cursor is trimmed away.

| Keymap | Mode(s) | Description |
| --- | --- | --- |
| `<C-l>` | Insert | Accept the current ghost suggestion. |
| `<leader>ta` | Normal | **T**oggle **A**utocomplete on/off (also `:ClaudeCompleteToggle`). |

---

### **AI Selection Transform (OpenRouter)**

Cursor-style "Cmd-K": select lines in visual mode, describe the change in a small floating prompt, and the selection is rewritten in place by GPT-5.6 Luna with reasoning off. Selections operate on whole lines; the whole file is sent as context (a context-size experiment in the bench showed it fixes edits that depend on definitions far from the selection at ~0.1 s extra), trimmed to a window around the selection only past ~48 KB. The result is applied as a single undo step — `u` reverts it — and is discarded (with a notice) if the buffer changed while the model was working.

| Keymap | Mode(s) | Description |
| --- | --- | --- |
| `<leader>ai` | Visual | Open the **AI** transform prompt for the selected lines. |
| `<CR>` / `<Esc>` | Prompt float | Submit the instruction / cancel. |

---

### **Formatting (`conform.nvim`, Full Profile)**

Buffers are also formatted automatically on save (1s timeout, falling back to the LSP formatter), except for C/C++ files.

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

`etc/` holds configuration for system paths, laid out as under `/etc`. Stow ignores it (`.stow-local-ignore`): system files are root-owned copies, not links into a home directory.

* **`etc/systemd/logind.conf.d/power-key.conf`** makes the power button suspend instead of powering off (logind's default). Cinnamon handles the button itself, so this only matters in i3.
* **`etc/X11/xorg.conf.d/50-touchpad.conf`** turns on tap-to-click, tap-and-drag, natural scrolling and disable-while-typing for every X session. Cinnamon sets these at runtime, but libinput's defaults have tapping and natural scrolling off, so without this file they're off in i3. It's named `50-` so it comes after the stock `40-libinput.conf` in `/usr/share/X11/xorg.conf.d/`.

Install them (and again after changing them here):

```sh
cd ~/dotfiles
sudo install -Dm644 etc/systemd/logind.conf.d/power-key.conf /etc/systemd/logind.conf.d/power-key.conf
sudo install -Dm644 etc/X11/xorg.conf.d/50-touchpad.conf /etc/X11/xorg.conf.d/50-touchpad.conf
```

The touchpad file applies from the next login. Reboot for the power-key file: restarting `systemd-logind` in a running session can end it.

In i3, logind handles the lid as well (`HandleLidSwitch=suspend`, its default; under Cinnamon `csd-power` does). logind ignores the lid for 30 seconds after boot, resume or a display change (`HoldoffTimeoutSec`), so closing it right after a resume does nothing.

## i3 Session

Under Cinnamon, `cinnamon-session` reaches `graphical-session.target`, which starts the user units `WantedBy` it (clipmenud, theme-switch, ...). In i3 nothing does, so:

* **`i3-session`** (`.local/bin/`), run once from the i3 config (`exec --no-startup-id ~/.local/bin/i3-session`, not `exec_always`), passes `DISPLAY`, `XAUTHORITY`, `XDG_CURRENT_DESKTOP` and `XDG_SESSION_TYPE` to systemd and dbus, then starts **`i3-session.target`** (`.config/systemd/user/`), which `BindsTo=graphical-session.target`. Units only for i3 (`bitday-wallpaper.service`, `picom.service`) are `WantedBy=i3-session.target`.
* It then waits on i3's IPC `shutdown` event and stops `graphical-session.target` when i3 exits (an in-place restart, `$mod+Shift+r`, doesn't count). That matters: the user's systemd outlives the X session (the tmux server keeps it alive), so i3-only units would otherwise keep running into the next Cinnamon login.

**`.config/i3/config`** is the stock config with these changes:

* **Keys:** Win is `$mod`. Focus and move use `h j k l` like tmux and Neovim (stock i3 uses `j k l ;`); split-horizontal moves to `$mod+b`, and focus-toggle between tiled and floating to `$mod+t`, since `$mod+space` opens rofi's window list. `$mod+Return` opens Alacritty. Brightness (`brightnessctl`), media (`playerctl`) and volume keys (5% steps) work.
* **Bar:** hidden until Win is held, like Cinnamon's auto-hiding panel (i3bar can't reveal on hover). The tray is on the primary screen.
* **Locking:** `xss-lock` runs `i3lock` (Kanagawa background) before suspend and when the X screensaver fires after 15 minutes idle (`xset s 900`); the screen turns off a minute later (`xset dpms`). Lid close and the power button go through logind (see [System Files](#system-files)).
* **Startup:** `i3-session`, then `dex` for XDG autostart entries (nm-applet, the polkit agent, ...), key repeat as in Cinnamon (`xset r rate 500 33`), and `xcape`, which turns a tap of Super into `Super+d`. These `exec` lines only run at login, not on `$mod+Shift+r`.
* **picom** runs from **`picom.service`** with **`.config/picom/picom.conf`** (GLX backend and vsync for now: picom 13 won't start without an explicit backend). **`.config/autostart/picom.desktop`** hides its XDG autostart entry, which Cinnamon would otherwise run too, alongside its own compositor.

Setup on a new machine: `mkdir -p ~/.config/autostart` before stowing (Cinnamon writes its startup-app settings there), then `systemctl --user enable bitday-wallpaper.service picom.service`.

## Desktop Light/Dark Switching

Cinnamon has a global dark-mode flag, `org.x.apps.portal color-scheme` (Settings → Themes → Settings → Dark mode). Apps read it as the freedesktop portal's `org.freedesktop.appearance color-scheme`, so libadwaita apps and browsers follow it.

* **`theme-switch [auto|light|dark]`** (`.local/bin/`) sets the flag, writes `dark`/`light` to `~/.local/state/theme-switch/mode` (which Neovim reads and watches instead of calling `gsettings`), and sets the things that don't read the flag: the GTK3 theme (`Orchis-Compact` / `Orchis-Dark-Compact`), the Cinnamon desktop theme (the same names; the light one needs `orchis-cinnamon-fix`), the icon theme (`Flat-Remix-Black-Light-darkPanel` / `Flat-Remix-Black-Dark`; `-darkPanel` only changes the tray icons, for the panel, which Orchis keeps dark in its light theme too) and `gtk-interface-color-scheme` in `~/.config/gtk-4.0/settings.ini`, for plain GTK4 apps (which on X11 only pick it up at launch). `auto` means dark from 18:00 to 06:00.
* **`theme-switch.timer`** runs it at 06:00 and 18:00 (missed runs catch up after suspend or boot), and **`theme-switch.service`** runs it at login. A manual `theme-switch dark` holds until the next 06:00 / 18:00. Change modes with `theme-switch` rather than the Dark mode setting in Cinnamon, which only sets the flag (Neovim, the GTK3 and icon themes won't follow).
* **`orchis-adw-combine`** builds `~/.config/gtk-4.0/gtk.css` from the light and dark Orchis libadwaita styles, with the dark half under `@media (prefers-color-scheme: dark)`, so libadwaita apps restyle live. Rerun it after updating Orchis, and don't use Orchis' `install.sh -l` (it replaces the file with fixed-variant symlinks).
* **`orchis-cinnamon-fix`** patches the light Orchis Cinnamon (desktop) themes for Cinnamon 6.6, whose menu, calendar and power applets use style classes Orchis doesn't style ([Orchis#583](https://github.com/vinceliuice/Orchis-theme/issues/583)). Cinnamon's default stylesheet is only a fallback for elements that no theme rule matches, and it's dark-only, so in the light themes the menu sidebar and highlights came out dark and the calendar and battery text white-on-white. The script appends, between marker comments, the default rules for those classes without their colours (copied from `/usr/share/cinnamon/theme/cinnamon.css` at run time) plus colours from Orchis' light palette. Rerun it after updating Orchis or Cinnamon.

* **`.config/gtk-3.0/gtk.css`** holds user GTK3 overrides: for now, a stronger shadow under the white desktop icon labels (`nemo-desktop`: Nemo's own default, which Orchis replaces with a faint one that washes out on BitDay's daytime sky).

Setup on a new machine: `mkdir -p ~/.config/systemd/user ~/.config/gtk-3.0` **before** stowing (otherwise stow links the whole directories: `systemctl enable` and GTK, e.g. its `bookmarks`, would write into the repo), then `orchis-adw-combine`, `orchis-cinnamon-fix` and `systemctl --user enable --now theme-switch.timer theme-switch.service`.

`theme-switch` also handles the terminal side:

* **Alacritty** (`.config/alacritty/`): `alacritty.toml` imports `~/.local/state/theme-switch/alacritty.toml`, a link that `theme-switch` points at `themes/kanagawa.toml` or `themes/gruvbox-light.toml`; Alacritty live-reloads every open window when it changes. The Gruvbox theme is the official alacritty-theme one; Kanagawa is kanagawa.nvim's `kanagawa_wave.toml` with the cursor in `#c8c093`.
  * Muffin 6.6.3 doesn't give new Alacritty windows focus on X11 ([linuxmint/muffin#772](https://github.com/linuxmint/muffin/issues/772), fixed upstream after 6.6.3), so `.bashrc` has the window's first shell activate it with `xdotool`. Files opened from Nemo run `alacritty -e nvim` without a shell, so Neovim's `init.lua` does the same. Remove both once Debian's Muffin includes the fix.
* **tmux**: `tmux.conf` picks its status theme from the mode file at startup (by hour without it), and `theme-switch` re-sources the matching theme file into the default server.
* **XTerm** still switches by the clock through `uxterm-setcolor` from `.bashrc`, which now only runs under XTerm (`$XTERM_VERSION`).

### Wallpaper (BitDay)

The wallpaper follows the time of day on its own: `.local/share/backgrounds/bitday-timed.xml` is a GNOME timed-slideshow XML, which Cinnamon's `csd-background` plays natively (no timer needed). It cycles BitDay's 12 images on a schedule set for Bangalore's daylight, which varies little over the year: sunrise (Mid Morning) by 06:15, the sun on the horizon (Mid Evening) by 17:45, Early Night by 19:00. The timings that come with BitDay (from [gnome-backgrounds-bitday](https://github.com/ghisvail/gnome-backgrounds-bitday)) suit a European summer instead, with sunset at 20:00. Each image fades into the next over the 10 minutes before its time.

**`.config/bitday/schedule.sh`** holds the schedule and the fade length, shared by both wallpaper scripts. **`bitday-timed-xml`** (`.local/bin/`) generates the XML from it: change the timings there and rerun it, rather than editing the XML (it then makes `csd-background` reload it; restart `bitday-wallpaper.service` in i3). It works around a bug in Cinnamon's wallpaper code (`gnome-bg.c` in libcinnamon-desktop): after drawing a slide it schedules the next redraw a whole slide's duration later rather than at the slide's end, so with one slide per image the wallpaper changed up to hours late, and short fades were almost never drawn. So each image is split into 5-minute slides (a change is at most 5 minutes late), and the fades last 10 minutes so a redraw always lands inside one. The lock screen works out the current image itself, so it was never affected.

**`bitday-resume-watch.service`** fixes the same lag after a suspend: those timers count only time awake, so after a resume the desktop kept the image from before the suspend for up to 5 minutes. The service runs `.local/bin/bitday-resume-watch`, which waits for logind's `PrepareForSleep(false)` on the system bus and then touches the XML's link, which makes `csd-background` reload it (it watches the link itself, not the file it points to).

**`bitday-wallpaper`** (`.local/bin/`) draws the same schedule in i3, where nothing plays the XML (`csd-background` runs without Cinnamon but never draws). Outside fades it sets the image with `xwallpaper`. During each fade it blends the two images with ImageMagick every 15 seconds and sets the blend, written with fast PNG compression to `$XDG_RUNTIME_DIR` (about 0.17s of CPU per frame, roughly 2 minutes a day). It works out the image from the clock on every pass and never sleeps longer than a minute, so it catches up within a minute of a resume. **`bitday-wallpaper.service`** runs it, `WantedBy=i3-session.target` so it never starts under Cinnamon (see [i3 Session](#i3-session)). wallutils' `settimed` was tried first: on X11 it needs feh, and a transition is only a single 50% blend halfway through.

* **Known gap, more than one monitor:** it only redraws when the image or blend changes, so after connecting a monitor (or any other screen change) the new screen can stay blank or the old one wrongly sized until the next change, up to hours outside fades. Run `systemctl --user restart bitday-wallpaper`; if a second monitor ever becomes a regular thing, have an autorandr postswitch hook do it.

The images aren't in the repo. On a new machine, download `BitDay-1920x1080.zip` from [bitday.me](https://bitday.me/download/#wallpapers) (use the screen's native resolution: scaling the pixel art blurs it), then:

```sh
mkdir -p ~/Pictures/walls/bitday ~/.local/share/backgrounds   # the latter before stowing
unzip -j BitDay-1920x1080.zip '1920x1080/*' -d ~/Pictures/walls/bitday
gsettings set org.cinnamon.desktop.background picture-uri "file://$HOME/.local/share/backgrounds/bitday-timed.xml"
bitday-timed-xml   # if the images aren't in ~/Pictures/walls/bitday, pass their directory
systemctl --user enable --now bitday-resume-watch.service
systemctl --user enable bitday-wallpaper.service   # for i3; mkdir -p ~/.config/systemd/user before stowing
```

The committed XML has absolute paths under `/home/syedf`; `bitday-timed-xml` rewrites them for the current home directory.

## Rofi Launcher

Rofi replaces Cinnamon's menu. Its theme follows the light/dark switch: **`rofi-launcher`** (`.local/bin/`) reads the dark-mode flag (`org.x.apps.portal color-scheme`) each time it opens. In dark mode it uses `kanagawa-wave`, in light mode rofi's bundled `gruvbox-light`. It also adds Super to rofi's cancel keys, so Super toggles the menu: `Super_L` in Cinnamon, and `Super+d` in i3, where xcape sends that after the Super press (closing on `Super_L` there would close the menu and reopen it). Everything that opens rofi goes through it:

| Key / Action | Opens |
| --- | --- |
| `Super` (also `Super+D` in i3) | Applications (`-show drun`) |
| `Super+Space` | Open windows (`-show window`) |
| `Ctrl+Alt+V` | Clipboard history (see [below](#clipboard-history-clipmenu)) |
| Panel applet (Debian logo, Cinnamon) | Applications |

* **`.config/rofi/themes/kanagawa-wave.rasi`** applies Alacritty's Kanagawa Wave colours to the bundled Gruvbox theme. **`.config/rofi/themes/compact.rasi`** sets the font, width, row count and spacing for both palettes and all pickers.
* **`rofi-dmenu`** (`.local/bin/`) is `rofi-launcher -dmenu`: themed rofi as a drop-in for `dmenu`, for scripts that pipe in a list and read back the choice. clipmenu uses it as its launcher.
* **`rofi-menu@syedf`** (`.local/share/cinnamon/applets/`) is a panel button that runs `rofi-launcher -show drun`.
* **`.local/share/applications/rofi-{lock,logout,restart,shutdown}.desktop`** add Lock Screen, Log Out, Restart and Shut Down to drun. They use Cinnamon's own commands, so the usual confirmation dialogs still appear. **`rofi-{lock,logout,restart,shutdown}-i3.desktop`** are the i3 versions (`OnlyShowIn=i3;`, so each session lists only its own): `loginctl lock-session` (which xss-lock answers with i3lock), `i3-msg exit`, `systemctl reboot` and `systemctl poweroff`, the last three behind **`rofi-confirm`** (`.local/bin/`), a No/Yes prompt in rofi. `~/.local/bin` isn't on i3's PATH, so they run it through `sh -c` with `$HOME`.

Setup on a new machine: `mkdir -p ~/.local/share/applications ~/.local/share/cinnamon/applets` **before** stowing. Otherwise stow links the whole directories, and Cinnamon would install applets and save their settings into the repo. `.stow-local-ignore` can't prevent this: ignoring a file only stops it from being linked, and stow still links the parent directory if it doesn't exist. Then add the applet to the panel through Applets settings, and the keybindings:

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

[clipmenu](https://github.com/cdown/clipmenu) (replacing diodon) keeps a history of CLIPBOARD only, meaning explicit copies such as Ctrl+C, `"+y` or Ctrl+Shift+C in terminals. PRIMARY (select, then middle-click) is left completely separate, so Neovim's copies to `"*` and normal selecting never land in the history.

* **`.config/clipmenu/clipmenu.conf`**: `selections clipboard` (don't record PRIMARY), `own_clipboard 1` (keep serving the last copy after its app exits; this only ever owns CLIPBOARD), `deduplicate 1`, `launcher rofi-dmenu` (the themed Rofi menu, see [Rofi Launcher](#rofi-launcher)).
* **`clipmenu-clip`** (`.local/bin/`) is what **Ctrl+Alt+V** runs. When you pick an entry, clipmenu always puts it into both PRIMARY and CLIPBOARD, and there's no option to change that, so the wrapper saves PRIMARY and puts it back afterwards (text only). Cancelling the menu leaves everything untouched.
* **`clipmenud.service`** (`.config/systemd/user/`) runs the daemon with the graphical session. `clipctl disable`/`enable` pauses recording, and `clipdel -d <regex>` deletes entries.

clipmenu isn't packaged for Debian. On a new machine, build and install it from source into `~/.local` (the build needs `libx11-dev` and `libxfixes-dev`; it needs `rofi` and `xsel` at run time), stow, then run `systemctl --user enable --now clipmenud.service`. The Ctrl+Alt+V keybinding is set up with the [Rofi ones](#rofi-launcher).

Disable diodon's autostart (or uninstall it) so the two don't fight over the clipboard.

## My Tmux Cheatsheet

**Prefix:** `C-a` (the default `C-b` is unbound; press `C-a C-a` to send a literal `C-a` through)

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
| `prefix P` | Open a centered 60%×60% native floating pane (tmux 3.8+), with scrollback and normal tmux navigation. |

Copy mode uses **vi keys** (`mode-keys vi`): `prefix [` to enter, then the usual vi motions with `Space` (begin selection), `Enter` (copy and exit), and `q` (quit).

### Behaviors

* **Mouse on**: click to select panes/windows, drag borders to resize, wheel to scroll.
* **Status bar on top**, with a second status line listing each pane as `index[WxH]` (the active pane is highlighted).
* **Terminal titles** are set to `pane_title window_name session_name`.
* **Escape time is 5ms**, so `Esc` in Neovim doesn't lag.
* The status bar uses the terminal's default background, so the theme's colors show through.

## My Pi Cheatsheet

[Pi](https://pi.dev) (`@earendil-works/pi-coding-agent`) is the terminal coding agent. Its config lives in `.pi/agent/`:

* **`settings.json`** — model defaults, external editor, packages, and per-extension settings (`piVim`, `rewind`).
* **`keybindings.json`** — key overrides on top of Pi's defaults.

Both are symlinked into `~/.pi/agent/`. Everything else in that directory (`auth.json`, `sessions/`, `npm/`, `models-store.json`, `trust.json`) is machine-local and stays out of the repo. Pi writes settings in place, so the symlinks survive `/settings`, `Ctrl+S` in `/model`, and `pi install`.

### Setup on a New Machine

```sh
npm install -g --ignore-scripts @earendil-works/pi-coding-agent
mkdir -p ~/.pi/agent
ln -s ~/Code/dotfiles/.pi/agent/settings.json ~/.pi/agent/settings.json
ln -s ~/Code/dotfiles/.pi/agent/keybindings.json ~/.pi/agent/keybindings.json
pi          # missing packages from settings.json install on first start; then /login for openai-codex
```

Terminal prerequisites: tmux needs `extended-keys on` and `extended-keys-format csi-u` (already in `tmux.conf`), and iTerm2 must send the left Option key as **Esc+** (Settings → Profiles → Keys → General), otherwise none of the `alt` bindings below reach Pi.

### Models

Provider is `openai-codex` (ChatGPT subscription OAuth). Startup model is `gpt-6-astra` at thinking level `high`. `Ctrl+P` cycles only through `gpt-6-astra`, `gpt-5.6-sol`, and `gpt-5.6-terra`; edit `enabledModels` or use `/scoped-models` to change the set. The footer shows Codex subscription usage (`pi-openai-codex-usage`); `/codex-usage` gives the full report.

### Packages

| Package | What it adds |
| --- | --- |
| `pi-vim` | Modal vim editing in the prompt (see below). |
| `pi-openai-codex-usage` | Codex usage bars in the footer and `/codex-usage`. |
| `pi-rewind-hook` | Claude Code-style rewind: file snapshots at every prompt and turn, offered inside `/fork` and `/tree`. |

`pi update --all` updates Pi and every package; `pi list` shows what is installed.

### Keybindings

Overrides in `keybindings.json`; everything else is Pi's default (`/hotkeys` lists them all).

| Keymap | Description |
| --- | --- |
| `Ctrl+Q` | Interrupt the agent / abort a running shell command (moved off `Esc` so vim mode owns it). |
| `Ctrl+Q Ctrl+Q` | With an empty editor: open the session tree. |
| `Alt+T` | Open the session tree (`/tree`). |
| `Shift+Alt+F` | Fork from an earlier prompt (`/fork`). |
| `Alt+R` | Resume picker (`/resume`). |
| `Alt+N` | New session (`/new`). |
| `Ctrl+G` | Edit the prompt in the minimal Neovim profile (`env NVIM_MINIMAL=1 nvim`). |
| `Ctrl+P` / `Shift+Ctrl+P` | Cycle enabled models forward / backward. |
| `Ctrl+L` | Model picker (`Ctrl+S` there saves the startup default). |
| `Shift+Tab` | Cycle thinking level; `Ctrl+T` collapses thinking blocks. |
| `Ctrl+O` | Expand or collapse tool output. |
| `Ctrl+X` | Copy the last assistant message (or the selected message in `/tree`). |
| `Ctrl+V` | Paste an image or text from the clipboard; screenshots render inline in iTerm2. |
| `Alt+Enter` | Queue a follow-up message (delivered when the agent is idle); plain `Enter` while working steers the current turn. |
| `Alt+Up` | Pull queued messages back into the editor. |
| `Ctrl+C` | Clear the editor; twice to exit. `Ctrl+D` exits when the editor is empty. |

Editor extras: `@` fuzzy-finds project files, `!cmd` runs a shell command and sends the output to the model, `!!cmd` runs it without sending, `Shift+Enter` inserts a newline.

### Vim Mode (`pi-vim`)

`Esc` or `Ctrl+[` leaves INSERT for NORMAL; the footer shows the mode. Motions (`w`, `f{char}`, `%`, `25gg`), operators with counts (`3dw`, `ci"`, `ya{`), text objects, `v` / `V` visual modes, `.` repeat, and `u` / `Ctrl+R` undo/redo all work. The unnamed register is kept internal (`clipboardMirror: never`), so yanks and deletes never touch the system clipboard; use the terminal's own copy for that.

The ex line talks to Pi:

| Command | Description |
| --- | --- |
| `:tree`, `:model opus`, `:{any-slash-command}` | Run the Pi command of that name; the draft prompt is restored afterwards. |
| `:!git status` / `:!!cmd` | Run in Pi's shell, with / without sending the output to the model. |
| `:q` / `:q!` | Quit only when the prompt is empty / force quit. |

### Sessions, Tree, and Rewind

Sessions are saved per working directory under `~/.pi/agent/sessions/`. `pi -c` continues the last one, `pi -r` opens the picker, `/name` labels the current one. Every session is a tree: `/tree` jumps to any earlier point and continues from there in the same file, `/fork` starts a new session file from an earlier prompt, `/clone` duplicates the current branch.

In `/tree`: `Ctrl+O` cycles the filter (default → no-tools → user-only → labeled-only → all), `Shift+L` labels a node, `Ctrl+←` / `Ctrl+→` fold and unfold branch segments, `Enter` selects. Leaving a branch offers to summarize it into the new position.

With `pi-rewind-hook`, selecting a node in `/tree` or `/fork` also asks what to do with files:

| Option | Files | Conversation |
| --- | --- | --- |
| Conversation only | unchanged | reset to that point |
| Restore all | restored | reset to that point |
| Code only | restored | unchanged |
| Undo last file rewind | back to before the last rewind | unchanged |

Snapshots live in the repo as `refs/pi-rewind/store` and are pruned after 30 days or 2000 snapshots; nodes labeled in `/tree` are never pruned, so label anything worth keeping. It only works inside a git repository.

### Context Files

Pi reads `AGENTS.md` (or `CLAUDE.md`) from `~/.pi/agent/`, every parent directory, and the cwd, concatenated. Project-specific Pi settings go in `.pi/settings.json` in the repo; `/trust` records the trust decision for that folder.
