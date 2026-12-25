# i3-tweaks → **Crimson** · a red-on-black Sway (Wayland) desktop

<p align="left">
  <img src="https://img.shields.io/badge/WM-Sway%20%2F%20SwayFX-ff2a4f?style=for-the-badge&logo=wayland&logoColor=white" alt="Sway" />
  <img src="https://img.shields.io/badge/Session-Wayland-0b0b0e?style=for-the-badge&logo=wayland&logoColor=ff2a4f" alt="Wayland" />
  <img src="https://img.shields.io/badge/Bar-Waybar-c4122f?style=for-the-badge" alt="Waybar" />
  <img src="https://img.shields.io/badge/Launcher-Rofi%202-6e0a1b?style=for-the-badge" alt="Rofi" />
  <img src="https://img.shields.io/badge/Terminal-foot-ff6b35?style=for-the-badge" alt="foot" />
  <img src="https://img.shields.io/badge/Shell-zsh%20%2B%20starship-ff2a4f?style=for-the-badge&logo=zsh&logoColor=white" alt="zsh" />
  <img src="https://img.shields.io/badge/Distros-Ubuntu%20%7C%20Arch%20%7C%20Fedora-17171d?style=for-the-badge" alt="Distros" />
</p>

A complete **Sway** tiling desktop for developers, with one red-on-black terminal theme across the window manager, bar, menus, notifications, lock screen, terminal, prompt, system monitor and GTK apps.

By **Hamad Ismail ([@hamadismail](https://github.com/hamadismail))**. This repo used to hold an i3/X11 setup (Nordic theme). That version is still in git history at commit `fee1bc2`.

<p align="center">
  <img src="screenshots/crimson-wallpaper.png" alt="Crimson wallpaper" width="860" />
</p>

---

## Contents

1. [Features](#-features)
2. [Palette](#-palette)
3. [What replaced what (i3 → Sway)](#-what-replaced-what-i3--sway)
4. [Repository layout](#-repository-layout)
5. [Install](#-install)
6. [Keybindings](#%EF%B8%8F-keybindings)
7. [Terminal & shell](#-terminal--shell)
8. [Customizing](#-customizing)
9. [Troubleshooting](#-troubleshooting)
10. [System tweaks & admin guides](#%EF%B8%8F-system-tweaks--administration-guides)

---

## ✨ Features

- **Native Wayland.** Sway 1.9+, with no X server except XWayland for legacy apps. Electron (VS Code, Chrome, Discord), Firefox, Qt and Java apps are set up to run natively through `sway-run`.
- **Modular sway config.** `config.d/` is split into variables, theme, input/output, autostart, keybinds, modes and rules. Machine-specific tweaks go in a git-ignored `99-local.conf`.
- **Waybar** as three floating islands on a transparent bar:
  - **left:** launcher, workspace icons, sway mode, scratchpad count, window title with app icons
  - **center:** clock (calendar tooltip, middle-click for the timezone menu) and universal now-playing (any MPRIS player, or any app playing audio)
  - **right:** live ▼▲ network speed, volume (mic shown when muted), brightness, battery, notification bell, ⚙ settings and ⏻ power
  - **drawers that open on hover:** CPU reveals RAM, temperature and disk. Tray icons (Wi-Fi, Bluetooth…) are always visible
  - **status pills only when they matter:** recording timer, night light, caffeine, pending updates
- **Settings hub** (⚙ on the bar, `Super + ,`, or the notification panel): one searchable menu for wallpaper, display scale, monitor layout, GTK theme, night light, timezone, time sync, power profile, input method, updates, Wi-Fi, Bluetooth, audio, do not disturb, config files, logs and more. Each entry shows its current state.
- **Searchable keybinding cheatsheet** (`Super + /`). Built from comments in the sway config, so it never goes stale. Pressing Enter runs the selected action.
- **Rofi 2 menus:** app launcher, run, window switcher (all workspaces), clipboard history with delete and wipe, emoji picker, wallpaper picker with thumbnails, power menu with confirmation, and a GNOME-style network menu (Wi-Fi list with signal bars and password prompt, wired connections and profiles, saved networks), and a Bluetooth menu (power, paired devices with battery, connect / forget, pair new devices).
- **Capture tools:**
  - screenshots (full, area, window, or area → annotate in swappy), each saved *and* copied to the clipboard, with Open / Annotate / Show-in-folder buttons in the notification
  - screen recording with a pulsing `● REC 00:42` timer in the bar
  - color picker that copies the hex code and shows a swatch
- **SwayNotificationCenter:** notification history, do-not-disturb, media controls, volume and brightness sliders, and a quick-action grid (its Wi-Fi and Bluetooth buttons open those menus; Wi-Fi, Bluetooth, night light and record light up red while they're on).
- **SwayOSD** pop-ups for volume and brightness, falling back to notification progress bars.
- **Lock & idle:** lock after 5 min, screens off after 10, lock before sleep, media paused on lock. The lock screen uses a blurred, darkened copy of your current wallpaper.
- **foot terminal in server mode**, so new windows open instantly. Alacritty is configured as a fallback.
- **A fast zsh** (about 40 ms to start, versus about 0.5 s with Oh My Zsh):
  - fuzzy Tab completion with previews (fzf-tab)
  - fish-style autosuggestions and live syntax highlighting
  - ↑/↓ history search for what you've typed
  - Ctrl+R fuzzy history
  - transient Starship prompt (scrollback keeps only `❯ cmd`)
  - zoxide-powered `cd`
- **Dialogs float.** Confirmations, prompts, sign-in popups and Zoom's many windows open floating and centred, even from apps that don't mark them as dialogs (`scripts/autofloat.sh` floats any new window asking for 960×720 or less). Screen-sharing bars (Zoom's "Stop Share", Chrome/Meet, Firefox) stay on top on every workspace.
- **Drop-down terminal** (`Super + \``), autotiling (spiral splits), passthrough mode for VMs, live gaps mode with a zen preset.
- **One palette everywhere:** sway, waybar, rofi, swaync, swayosd, swaylock, alacritty, btop, starship, fastfetch, fzf, zsh syntax highlighting, GTK3 and GTK4/libadwaita, Flatpak, and the LightDM or tuigreet login screen.
- **Optional SwayFX** adds blur, shadows, rounded corners and inactive-window dimming. It is enabled automatically when detected.
- **Interactive installer** for Ubuntu/Debian, Arch, Fedora, openSUSE and Void. It skips packages your repos don't have, backs up everything it replaces, and has `--dry-run`.

---

## 🎨 Palette

| Role | Hex | | Role | Hex |
| :-- | :-- | :-- | :-- | :-- |
| Background | `#0b0b0e` | | **Crimson (accent)** | `#ff2a4f` |
| Surface | `#17171d` | | Crimson dim | `#c4122f` |
| Overlay | `#1f1f27` | | Crimson deep | `#6e0a1b` |
| Border | `#2b1218` | | Ember (warn) | `#ff6b35` |
| Muted text | `#5c4f55` | | Amber | `#ffb347` |
| Text | `#e8e2e4` | | Mint (ok) | `#7bd88f` |

Font: **Iosevka Nerd Font** (bundled in `.local/share/fonts`).

---

## 🔁 What replaced what (i3 → Sway)

| i3 / X11 | Crimson / Wayland |
| :-- | :-- |
| i3 / i3-gaps | **sway** (or **SwayFX**) |
| polybar | **waybar** |
| picom | built into sway (SwayFX for blur, shadows, corners) |
| feh (wallpaper) | sway's `output * bg` + `wallpaper.sh` |
| dunst | **swaync** (notification center) + **swayosd** |
| i3lock + xss-lock | **swaylock** + **swayidle** |
| maim + xclip + xdotool | **grim** + **slurp** + **wl-clipboard** (+ swappy) |
| — | **wf-recorder** (screen recording), **cliphist** (clipboard history) |
| rofi (X11) | **rofi 2.x** (native Wayland) |
| conky widgets | waybar hardware chips + `Super + /` cheatsheet |
| neofetch | **fastfetch** |
| Oh My Zsh + Oh My Posh | modular zsh (`~/.config/zsh`) + fzf-tab + **starship** |
| alacritty | **foot** (server mode), alacritty as fallback |
| xbacklight | **brightnessctl** / swayosd |
| LightDM (Nord) | LightDM (Crimson) **or** greetd + **tuigreet** |

---

## 📁 Repository layout

> Folders starting with `_` map to the root filesystem: **`_etc` → `/etc`**, **`_usr` → `/usr`**.

```text
i3-tweaks/
├── .config/
│   ├── sway/
│   │   ├── config                 # entry point: includes config.d/*.conf
│   │   ├── config.d/              # 00-variables … 60-rules (one topic per file)
│   │   ├── extras/swayfx.conf     # copied to config.d/ only if SwayFX is installed
│   │   └── scripts/               # launcher, powermenu, screenshot, record, volume, …
│   ├── waybar/                    # config.jsonc, style.css, scripts/{media,updates}.sh
│   ├── rofi/                      # config.rasi + themes/{crimson,menu,powermenu,confirm}.rasi
│   ├── swaync/                    # notification center config + CSS
│   ├── swayosd/                   # volume/brightness OSD CSS
│   ├── swaylock/  swayidle/       # lock screen + idle timeouts
│   ├── foot/foot.ini              # default terminal
│   ├── alacritty/                 # fallback terminal + themes/crimson.toml (nord & github kept)
│   ├── zsh/                       # env · options · completion · plugins · keybinds · aliases · functions · prompt
│   ├── fastfetch/                 # config + skull logo
│   ├── btop/                      # config + crimson theme
│   ├── gtk-3.0/  gtk-4.0/         # Adwaita-dark + crimson accent overrides
│   ├── xdg-desktop-portal/        # screen sharing via wlr, file pickers via GTK
│   ├── starship.toml              # prompt
│   ├── fontconfig/fonts.conf      # Inter as UI font, sharp text rendering for every app
│   ├── mpd/                       # music player daemon config
├── _etc/
│   ├── greetd/config.toml         # optional tuigreet login
│   └── lightdm/                   # crimson LightDM greeter
├── _usr/
│   ├── local/bin/sway-run         # session launcher (Wayland env, NVIDIA/VM detection, logs)
│   └── share/wayland-sessions/    # "Sway (Crimson)" login-screen entry
├── .local/share/fonts/  .fonts/   # Iosevka Nerd Font + free coding fonts
├── Pictures/Wallpapers/           # 5 motivational designs (crimson.png is the default) + 004.png
├── tools/make-wallpapers.py       # regenerates them: your own lines, any resolution
├── .zshrc  .zshenv  .bashrc       # .zshrc just loads ~/.config/zsh/*.zsh
├── install.sh                     # first-time setup
└── update.sh                      # later updates: sync only what changed
```

---

## 🚀 Install

### Automatic (recommended)

```bash
git clone https://github.com/hamadismail/i3-tweaks.git
cd i3-tweaks
./install.sh --dry-run   # optional: see every command first, changes nothing
./install.sh             # interactive
./install.sh --yes       # accept the recommended answer to every question
```

The installer:

1. Installs packages for your distro and skips any your repos don't carry.
2. Backs up `~/.config/{sway,waybar,rofi,…}`, `.zshrc` and `.bashrc` to `~/.config-backup/crimson-<date>/`.
3. Copies configs, fonts and wallpapers, and enables the SwayFX extras if SwayFX is installed.
4. Installs `/usr/local/bin/sway-run` and the **Sway (Crimson)** login-screen entry. Any system file it overwrites is kept as `<file>.crimson-bak`.
5. Lets you either keep your login manager (with a Crimson LightDM theme) or switch to greetd + tuigreet.

Then log out and pick **Sway (Crimson)**. Your old i3 session stays available as a fallback.

### Updating (machines that already ran `install.sh`)

```bash
cd i3-tweaks
./update.sh              # pull, sync what changed, reload Sway
./update.sh --dry-run    # preview only
```

- **Pulls** the latest version and lists the new commits.
- **Syncs only the files that changed since your last install or update.** It remembers the applied commit in `~/.local/state/crimson/installed-commit`. The first run on a machine installed before `update.sh` existed compares every file once.
- **Backs up files you edited yourself** to `~/.config-backup/update-<date>/` before replacing them. Per-machine files are never touched: `sway/config.d/99-local.conf`, `sway/env` and `zsh/local.zsh`.
- **Removes** files deleted from the repo, but only if you never edited them.
- **Installs newly added packages**, and updates system files (`sway-run`, the session entry, your Crimson login screen) only when they changed. It asks before using sudo.
- **Reloads** Sway, waybar and the notification center, then offers to update the zsh plugins.

Other options: `--yes` (no questions, backups still made), `--no-pull`, `--no-packages`, `--full` (compare every file).

### Packages (Ubuntu 26.04; Debian 13 is similar)

```bash
sudo apt install sway swaybg swayidle swaylock xwayland waybar sway-notification-center swayosd \
  rofi rofimoji wtype grim slurp swappy wf-recorder wl-clipboard cliphist hyprpicker imagemagick \
  xdg-desktop-portal-wlr xdg-desktop-portal-gtk mate-polkit gnome-keyring x11-xserver-utils \
  pipewire-pulse wireplumber pavucontrol brightnessctl playerctl wlsunset autotiling \
  network-manager-gnome blueman foot alacritty thunar imv mpv btop fastfetch starship \
  eza bat fd-find fzf zoxide ripgrep jq libnotify-bin zsh \
  papirus-icon-theme bibata-cursor-theme fonts-inter fonts-noto-color-emoji nwg-look wdisplays
# optional terminal login:  sudo apt install greetd tuigreet
```

### Packages (Arch)

```bash
sudo pacman -S --needed sway swaybg swayidle swaylock xorg-xwayland waybar swaync swayosd \
  rofi rofimoji wtype grim slurp swappy wf-recorder wl-clipboard cliphist hyprpicker imagemagick \
  xdg-desktop-portal-wlr xdg-desktop-portal-gtk mate-polkit gnome-keyring xorg-xrdb \
  pipewire-pulse wireplumber pavucontrol brightnessctl playerctl wlsunset autotiling \
  network-manager-applet blueman foot alacritty thunar imv mpv btop fastfetch starship \
  eza bat fd fzf zoxide ripgrep jq libnotify pacman-contrib zsh \
  papirus-icon-theme inter-font ttf-iosevka-nerd noto-fonts-emoji nwg-look wdisplays
yay -S bibata-cursor-theme-bin        # optional: swayfx (eye candy), greetd-tuigreet (login)
```

### Manual

```bash
cp -r .config/* ~/.config/
cp .zshrc .bashrc ~/        # zsh plugins download on first start (needs git)
cp -r .local/share/fonts/* ~/.local/share/fonts/ && fc-cache -f
cp -r Pictures/Wallpapers ~/Pictures/
chmod +x ~/.config/sway/scripts/*.sh ~/.config/waybar/scripts/*.sh
sudo install -Dm755 _usr/local/bin/sway-run /usr/local/bin/sway-run
sudo install -Dm644 _usr/share/wayland-sessions/sway-crimson.desktop /usr/share/wayland-sessions/
# SwayFX only:
cp ~/.config/sway/extras/swayfx.conf ~/.config/sway/config.d/90-swayfx.conf
```

---

## ⌨️ Keybindings

> `Super` = Windows key. **Press `Super + /` for a searchable list of every binding.**

### Apps & menus

| Keys | Action |
| :-- | :-- |
| `Super + Enter` | Terminal (foot) |
| `Super + Shift + Enter` | Floating terminal |
| `` Super + ` `` | Drop-down terminal (toggle) |
| `Super + d` / `Super + Shift + d` | App launcher / run command |
| `Super + Tab` | Window switcher (all workspaces) |
| `Super + Shift + v` | Clipboard history |
| `Super + .` | Emoji picker |
| `Super + /` | Keybinding cheatsheet |
| `Super + b` · `Super + n` · `Super + Shift + b` | Browser · file manager · code editor |
| `Super + Ctrl + Esc` | btop |
| `Super + Shift + w` / `Super + Ctrl + w` | Wallpaper picker / random wallpaper |
| `Super + o` | Display menu: text size (crisp), scale (HiDPI) and resolution, saved per machine |
| `Super + ,` | Settings hub: every tweak in one menu |
| `Super + Ctrl + t` | Timezone menu: search any city, or auto-detect from your location |

### Windows & layout

| Keys | Action |
| :-- | :-- |
| `Super + q` / `Alt + F4` | Close window |
| `Super + h j k l` / arrows | Focus |
| `Super + Shift + h j k l` / arrows | Move window |
| `Super + g` / `v` / `t` | Split horizontal / vertical / toggle |
| `Super + f` | Fullscreen |
| `Super + s` / `w` / `e` | Stacking / tabbed / toggle split |
| `Super + Shift + Space` or `Super + Shift + f` | Float / tile (centered) |
| `Super + Space` | Focus tiling ↔ floating |
| `Super + Shift + s` | Sticky window |
| `Super + a` / `Super + z` | Focus parent / child |
| `Super + u` | Jump to urgent window |
| `Super + Shift + -` / `Super + -` | Send to / show scratchpad |

### Workspaces & monitors

| Keys | Action |
| :-- | :-- |
| `Super + 1 … 0` | Go to workspace |
| `Super + Shift + 1 … 0` | Move window there and follow |
| `Super + [` `]` · `Super + Ctrl + h` `l` · `Super + wheel` | Previous / next workspace |
| `Super + Backspace` | Last workspace |
| `Super + Ctrl + Shift + h` `l` / arrows | Move workspace to other monitor |

### Modes

| Keys | Action |
| :-- | :-- |
| `Super + r` | **Resize**: `hjkl`/arrows ±40px, `Shift` ±10px, `Esc` to exit |
| `Super + Shift + g` | **Gaps**: `i`/`I` inner, `o`/`O` outer, `0` reset, `z` zen |
| `Super + Shift + Esc` | **Passthrough**: all keys go to the app (VMs, RDP) |

### Capture & tools

| Keys | Action |
| :-- | :-- |
| `Print` | Screenshot: focused monitor |
| `Shift + Print` / `Super + Shift + x` | Screenshot: area |
| `Super + Print` | Screenshot: focused window |
| `Ctrl + Print` | Screenshot area → annotate (swappy) |
| `Super + Shift + r` / `Super + Ctrl + r` | Record area / full screen (press again to stop) |
| `Super + Shift + p` | Color picker → clipboard |
| `Super + Shift + t` | Night light |
| `Super + Shift + n` / `Super + Ctrl + n` / `Super + Esc` | Notification center / DND / dismiss all |
| `Super + Ctrl + b` | Show / hide waybar |

### Media & session

| Keys | Action |
| :-- | :-- |
| Volume / mic / media / brightness keys | With on-screen display (work on the lock screen too) |
| `Super + =` / `Super + Shift + =` / `Super + p` | Volume up / down / play-pause (no media keys) |
| `Super + x` | Lock |
| `Super + Shift + c` | Reload sway |
| `Super + Shift + e` / `Super + Shift + q` | Power menu |

### Mouse on the bar

| Where | Left | Right | Middle | Scroll |
| :-- | :-- | :-- | :-- | :-- |
| Logo | launcher | cheatsheet | | |
| Clock | date format | calendar mode | timezone menu | months |
| Media | play/pause | next | previous | next / previous |
| CPU (hover: RAM · temp · disk) | btop | | | |
| Network | toggle speed ↔ SSID | network menu | | |
| Volume | pavucontrol | mute | mic mute | volume |
| Brightness | | | | brightness |
| Updates | upgrade in terminal | | | |
| Bell | notification center | DND | | |
| ⚙ Settings | settings hub | notification center | | |
| ⏻ Power | power menu | lock | | |

---

## 💻 Terminal & shell

**foot** is the terminal. Sway starts `foot --server`, so every new window opens instantly through `footclient`. `scripts/term.sh` falls back to alacritty if foot isn't installed.

**zsh** loads in about 40 ms. `~/.zshrc` only sources the modules in `~/.config/zsh/`. A small built-in loader clones the plugins on first start, and `zplug-update` updates them:

| Plugin | What you get |
| :-- | :-- |
| fzf-tab | Tab opens a fuzzy menu with previews: directory trees for `cd`, file contents for `nvim`/`bat`, diffs for `git add`, `systemctl status`, process command lines for `kill` |
| zsh-autosuggestions | grey ghost text from history and completions |
| zsh-syntax-highlighting | commands, paths, strings and errors colored as you type |
| zsh-history-substring-search | type part of a command, then ↑/↓ |
| zsh-completions | hundreds of extra completion definitions |

| Keys | Action |
| :-- | :-- |
| `Tab` · `<` `>` | Fuzzy completion · switch group |
| `→` / `End` · `Ctrl + →` | Accept suggestion · accept one word |
| `↑` / `↓` | History search for the typed prefix |
| `Ctrl + R` · `Ctrl + T` · `Alt + C` | Fuzzy history · insert file path · cd into directory |
| `Esc Esc` | Toggle `sudo` (on the current or last command) |
| `Ctrl + X Ctrl + E` | Edit the command in `$EDITOR` |
| `Ctrl + Z` | Resume last job (empty line) · stash the half-typed line |
| `Ctrl + Backspace` / `Ctrl + Del` | Delete word (stops at `/`) |
| foot: `Ctrl + Shift + Z` / `X` | Jump to previous / next prompt |
| foot: `Ctrl + Shift + O` | Pick a URL on screen to open |

**Prompt.** Starship draws a two-line `┌─[ user@host ]─[ ~/dir ]─[ main ]` prompt with language versions, command duration, exit status and time. After you run a command it collapses to `❯ cmd`. Set `CRIMSON_TRANSIENT=0` in `~/.config/zsh/local.zsh` to keep full prompts. Without starship, a built-in prompt with the same look is used.

**Handy commands:**
- `fe` fuzzy-opens files in the editor, `fcd` fuzzy-cds, `fkill` fuzzy-kills processes, `fbr` checks out a git branch
- `x` extracts any archive, `mkcd`, `up 3`, `bak`, `serve`, `cheat tar`, `weather`
- `palette` prints the theme colors, `zsh-bench` times shell startup
- git shorthands: `gs` `ga` `gc` `gcm` `gco` `gp` `gl` `glog` …

**nvm** loads lazily: your default Node is on `PATH` immediately, and `nvm` itself loads the first time you type it.

---

## 🛠 Customizing

| I want to… | Edit |
| :-- | :-- |
| Change apps (terminal, browser, editor) | `sway/config.d/00-variables.conf` (browser follows `xdg-settings` by default) |
| Change the timezone | `Super + Ctrl + t` or middle-click the clock. It's system-wide and asks for your password once (no terminal needed) |
| Make everything bigger (normal-DPI screen, e.g. 1366×768 / 1080p desktop) | `Super + o` → **text 125%**. Apps draw larger natively and stay sharp, like i3. Then set Chrome's page zoom and VS Code's `window.zoomLevel` as the notification says |
| Make everything bigger (high-DPI laptop panel) | `Super + o` → scale 1.25 / 1.5. It's saved to `99-local.conf` |
| Change keyboard layout, touchpad, monitors | `sway/config.d/20-input-output.conf` (`swaymsg -t get_outputs`, or use `wdisplays`) |
| Machine-only overrides | create `sway/config.d/99-local.conf` (git-ignored) |
| Extra env vars for the session | create `~/.config/sway/env` (sourced by `sway-run`) |
| Recolor everything | palette at the top of `sway/config.d/10-theme.conf`, `waybar/style.css`, `rofi/themes/crimson.rasi`, `swaync/style.css` |
| Add a binding to the cheatsheet | put `#> Category \| Description` on the line above the `bindsym` |
| Shell aliases, env vars, tokens | `~/.config/zsh/local.zsh` (git-ignored, loaded last) |
| Terminal font / opacity / colors | `~/.config/foot/foot.ini` |
| Interface & web font (Inter), text sharpness | `~/.config/fontconfig/fonts.conf` (all apps); the session sets the GTK/Chrome UI font to the best installed of Inter, Adwaita Sans, Ubuntu Sans, Noto Sans |
| Night-light warmth | `NIGHTLIGHT_TEMP=3500` in `~/.config/sway/env` |
| Wallpapers | five motivational Crimson designs are included (DISCIPLINE, the loop, no excuses, SHIP IT., wake·build·repeat). Pick with `Super + Shift + w` or randomize with `Super + Ctrl + w`. Add your own images to `~/Pictures/Wallpapers` |
| Wallpaper text / resolution | edit the lines in `tools/make-wallpapers.py`, then `python3 tools/make-wallpapers.py 1920 1200` (any size) |

Waybar reloads its CSS when you save. For everything else press `Super + Shift + c`.

---

## 🩺 Troubleshooting

- **Zoom screen sharing (black screen, can't stop sharing):** Zoom needs `enableWaylandShare=true` in `zoomus.conf`; `scripts/app-tweaks.sh` sets it at login (quit Zoom first, it rewrites the file on exit). The share toolbar with **Stop Share** floats on top on every workspace; `Alt + S` in Zoom also stops sharing. With one monitor the portal shares it at once; with several, a menu asks which.
- **A dialog still opens as a tile, or a main window floats:** `Super + Shift + Space` toggles it. To change what counts as small, set `AUTOFLOAT_MAX` (default `960x720`) or `AUTOFLOAT_SKIP` (an app_id/class regex) before `autofloat.sh` in `30-autostart.conf`, or add a `for_window` rule in `60-rules.conf`.
- **Blurry at scale 1.25 on a normal screen:** fractional scaling resamples pixels, which shows on low/medium-DPI screens. Use scale 1 and `Super + o` → **text 125%** instead: GTK text scaling + `Xft.dpi` make apps draw larger natively, the way X11/i3 did.
- **Everything is tiny on a laptop:** the panel is high-resolution and Sway starts at scale 1. Press `Super + o` and pick a scale, or put `output eDP-1 scale 1.5` in `~/.config/sway/config.d/99-local.conf`. Apps that look blurry after scaling are XWayland apps (see below).
- **Brightness keys do nothing:**
  1. Run `brightnessctl -l -c backlight` to list devices. The script uses the real panel (`intel_backlight`, `amdgpu_bl*`) rather than `acpi_video0`. Force one with `BACKLIGHT_DEVICE=name` in `~/.config/sway/env`.
  2. If you get "permission denied", run `sudo usermod -aG video $USER`, then log out and back in. The installer does this for you.
  3. Run `wev` and press the key to confirm Sway receives `XF86MonBrightnessUp`.
- **"tuigreet not found" / login screen flickers:** Ubuntu 24.04 and Linux Mint 22 don't package tuigreet. Keep LightDM and pick **Sway (Crimson)** from its session menu. Back to LightDM: `sudo systemctl disable greetd && sudo systemctl enable lightdm`.
- **Older distros (Ubuntu 24.04, Mint 22, Debian 12):** the installer skips packages your repos don't have and lists them as "Not in your repos, skipped". Without SwayOSD, volume and brightness use notification pop-ups instead.
- **Logs:** `~/.local/state/crimson/sway.log` and `waybar.log`.
- **Icons are boxes:** the Nerd Font is missing. Run `fc-list | grep -i "Iosevka Nerd"`, then `fc-cache -f`.
- **NVIDIA (proprietary):** `sway-run` adds `--unsupported-gpu` and the usual env vars automatically. Use driver 555 or newer.
- **Blurry apps:** at a fractional scale (1.25, 1.5…), apps running through XWayland are drawn at 1× and stretched. Open **Settings → Which apps are blurry?** to see which windows run through XWayland and why. Common causes:
  - **Snap VS Code**: its launcher forces `--ozone-platform=x11`. Install the `.deb` from Microsoft's apt repo instead (`~/remove-snap.sh` does this); your settings and extensions carry over.
  - **Flatpak apps**: `flatpak override --user --socket=wayland --env=ELECTRON_OZONE_PLATFORM_HINT=auto <app-id>`
  - **Old Chromium/Electron apps**: start them with `--ozone-platform-hint=auto` (Chrome: `chrome://flags` → "Preferred Ozone platform" → Auto).
  - **Wrong session**: log in with **Sway (Crimson)**, not plain "Sway"; only `sway-run` sets the Wayland variables.
- **Soft, fuzzy text at scale 1** (low-DPI screens): the config tells apps your panel is RGB (`output * subpixel rgb`) and switches GTK4 to classic hinting. If text shows coloured fringes, put `output * subpixel none` (or `bgr`) in `99-local.conf`.
- **Screen sharing (Meet, Zoom, OBS) shows black:** check that `xdg-desktop-portal-wlr` is installed, then run `systemctl --user restart xdg-desktop-portal`.
- **Find a window's `app_id` for a rule:** `swaymsg -t get_tree | jq '.. | select(.focused?) | {app_id, class: .window_properties.class}'`
- **Back to i3:** pick the i3 session on the login screen. The old configs stay in `~/.config/i3` and in git history.

---

## 🛠️ System Tweaks & Administration Guides

### 1. Flatpak & XDG Desktop Portal Configuration

To ensure Flatpak applications integrate seamlessly with your home directory, GTK themes, icons, screenshots, and default browser:

1. **Grant Filesystem Access:**
   ```bash
   # System-wide mode
   sudo flatpak override --filesystem=$HOME

   # User mode
   flatpak --user override --filesystem=$HOME
   ```

2. **Apply GTK Themes and Icons to Flatpak Apps:**
   ```bash
   # Color theme
   flatpak --user override --env=GTK_THEME=Adwaita:dark

   # Icon theme
   flatpak --user override --env=ICON_THEME=Papirus-Dark
   ```

3. **Manage Screenshot Permissions (`xdg-desktop-portal`):**
   ```bash
   # Grant screenshot permission to an app (e.g., Flameshot)
   flatpak permission-set screenshot screenshot org.flameshot.Flameshot yes

   # Reset screenshot permissions for a specific app
   flatpak permission-reset --app=org.flameshot.Flameshot screenshot screenshot

   # Wipe the entire screenshot permission store (prompts all apps again)
   flatpak permission-remove screenshot screenshot

   # Verify current permissions for an app
   flatpak permission-show org.flameshot.Flameshot
   ```

4. **Enable Opening Links in Browser Tabs from Sandboxed Flatpaks:**
   ```bash
   # Install XDG Desktop Portal packages
   sudo pacman -S xdg-desktop-portal xdg-desktop-portal-gtk xdg-desktop-portal-wlr   # Ubuntu: sudo apt install xdg-desktop-portal-wlr xdg-desktop-portal-gtk

   # Restart user portal services
   systemctl --user restart xdg-desktop-portal
   systemctl --user restart xdg-desktop-portal-gtk

   # Test opening a URL from inside a Flatpak sandbox
   flatpak run --command=xdg-open com.spotify.Client https://www.google.com
   ```

---

### 2. Fixing Postman Flatpak Crashing Issue

If Postman crashes due to missing proxy SSL certificates, generate a self-signed proxy CA certificate in its configuration directory:

```bash
mkdir -p ~/.var/app/com.getpostman.Postman/config/Postman/proxy
cd ~/.var/app/com.getpostman.Postman/config/Postman/proxy

openssl req -subj '/C=US/CN=Postman Proxy' \
  -new -newkey rsa:2048 -sha256 -days 365 -nodes -x509 \
  -keyout postman-proxy-ca.key \
  -out postman-proxy-ca.crt
```

---

### 3. Disk Encryption and Decryption Using LUKS

#### 🔐 Create & Mount an Encrypted Disk

1. **Initialize LUKS Encryption** *(Replace `/dev/sdX` with your target partition/device)*:
   ```bash
   sudo cryptsetup -y luksFormat /dev/sdX
   ```

2. **Unlock/Open the Encrypted Disk:**
   ```bash
   sudo cryptsetup -v luksOpen /dev/sdX <name-encrypted-disk>
   ```

3. **Format the Unlocked Mapper Device:**
   ```bash
   sudo mkfs.exfat /dev/mapper/<name-encrypted-disk>
   ```

4. **Mount the Encrypted Disk:**
   ```bash
   sudo mkdir -p /mnt/<directory-name>
   sudo mount /dev/mapper/<name-encrypted-disk> /mnt/<directory-name>
   ```

5. **Unmount & Lock the Disk When Finished:**
   ```bash
   sudo umount /mnt/<directory-name>
   sudo cryptsetup -v luksClose <name-encrypted-disk>
   ```

#### ❌ Remove Disk Encryption Permanently

1. **Erase all LUKS keyslots (Destroys all data on disk):**
   ```bash
   sudo cryptsetup erase /dev/sdX
   ```

2. **Format the Disk for Standard Use:**
   ```bash
   sudo mkfs.exfat /dev/sdX
   ```

---

### 4. Check Disk Read and Write Speed

Run quick direct-I/O sequential read/write benchmarks using `dd`:

```bash
# Test Sequential Write Speed (1 GiB test file)
sudo dd if=/dev/zero of=testfile bs=1M count=1024 oflag=direct status=progress

# Test Sequential Read Speed
sudo dd if=testfile of=/dev/zero bs=1M count=1024 iflag=direct status=progress

# Clean up test file
sudo rm -f testfile
```

---

## 👤 Author & Contributing

- **Author:** **Hamad Ismail** ([@hamadismail](https://github.com/hamadismail))
- **Email:** [hamad.ismail.gub@gmail.com](mailto:hamad.ismail.gub@gmail.com)

Suggestions, bug reports, and pull requests are welcome! Feel free to open an issue or submit a PR on [GitHub](https://github.com/hamadismail/i3-tweaks).
