# i3-tweaks — Modern Nordic i3wm Desktop Environment

<p align="left">
  <img src="https://img.shields.io/badge/OS-Arch%20Linux-1793D1?style=for-the-badge&logo=arch-linux&logoColor=white" alt="Arch Linux" />
  <img src="https://img.shields.io/badge/WM-i3--gaps%20%2F%20i3wm-88C0D0?style=for-the-badge&logo=i3&logoColor=white" alt="i3wm" />
  <img src="https://img.shields.io/badge/Bar-Polybar-BF616A?style=for-the-badge" alt="Polybar" />
  <img src="https://img.shields.io/badge/Launcher-Rofi-81A1C1?style=for-the-badge" alt="Rofi" />
  <img src="https://img.shields.io/badge/Terminal-Alacritty-F46D01?style=for-the-badge&logo=alacritty&logoColor=white" alt="Alacritty" />
  <img src="https://img.shields.io/badge/Theme-Nordic%20Dark-2E3440?style=for-the-badge" alt="Nord Theme" />
</p>

A complete, cohesive, and ergonomic **i3 Window Manager** configuration crafted by **Hamad Ismail ([@hamadismail](https://github.com/hamadismail))**. Designed around the **Nordic Dark** color palette with Frost and Aurora accents, this setup delivers a fast, distraction-free tiling workflow with dual Polybar status bars, custom Rofi menus, hardware-accelerated Picom blur and rounded corners, Alacritty terminal, and Conky desktop widgets.

---

## Table of Contents

1. [Features](#-features)
2. [Screenshots](#-screenshots)
3. [Repository Structure](#-repository-structure)
4. [Required Packages](#-required-packages)
5. [Installation & Setup Guide](#-installation--setup-guide)
6. [Keybindings Reference](#-keybindings-reference)
7. [System Tweaks & Administration Guides](#-system-tweaks--administration-guides)
   - [Flatpak & XDG Desktop Portal Configuration](#1-flatpak--xdg-desktop-portal-configuration)
   - [Postman SSL Proxy Fix](#2-fixing-postman-flatpak-crashing-issue)
   - [Disk Encryption & Decryption (LUKS)](#3-disk-encryption-and-decryption-using-luks)
   - [Disk Read & Write Speed Benchmarks](#4-check-disk-read-and-write-speed)
8. [Author & Contributing](#-author--contributing)

---

## ✨ Features

- **Unified Nordic Dark Aesthetic**: Consistent Nord + Frost color scheme across `i3`, `Polybar`, `Rofi`, `Alacritty`, `Conky`, `GTK-3.0`, and `LightDM`.
- **Ergonomic Vim & Arrow Navigation**: Seamless window focus, movement, and resizing using both Vim keys (`Mod + h/j/k/l`) and arrow keys.
- **Dual Polybar Layout**: Top and bottom status bars with powerline glyphs, workspace icons, live network speeds, universal media playback indicator & controls (YouTube, Chrome, Firefox, VLC, Spotify, mpv, or any active audio stream), CPU/RAM/disk usage, temperature, audio, system tray, and interactive theme/color switchers.
- **Custom Rofi Applets**: Dedicated Rofi menus for application launching, window switching, emoji picking, color/theme switching, and session power management.
- **Modern Compositing (`Picom`)**: GLX backend with `dual_kawase` background blur, rounded corners (`8px`), soft shadows, and smooth window fade transitions.
- **Smart Window Rules**: Automatic floating and centering for dialogs, file pickers, media players (`mpv`, `feh`), audio mixer (`pavucontrol`), and a dedicated floating terminal mode (`Mod + Shift + Enter`).
- **Full Multimedia & Screenshot Suite**: Out-of-the-box bindings for PulseAudio/PipeWire volume, `playerctl`/`mpc` media playback, `brightnessctl` screen brightness, and `maim` + `xclip` screenshots with desktop notifications.

---

## 📸 Screenshots

### Previous Configuration View
<p float="left">
  <img src="screenshots/old-config-1.png" alt="Old Configuration 1" width="420" />
  <img src="screenshots/old-config-2.png" alt="Old Configuration 2" width="420" />
</p>

---

## 📁 Repository Structure

> **Important Note on Root Directories:**
> In this repository, **`_etc` represents the system `/etc` directory** and **`_usr` represents the system `/usr` directory**.

```text
i3-tweaks/
├── .config/
│   ├── alacritty/          # Alacritty terminal config & Nord/GitHub color themes
│   ├── conky/              # Desktop system monitor & keybinding cheat-sheet widgets
│   ├── feh/                # Image viewer & wallpaper themes
│   ├── gtk-3.0/            # GTK3 appearance settings (Nordic-darker + Papirus)
│   ├── i3/                 # Core i3wm configuration (.config/i3/config)
│   ├── mpd/                # Music Player Daemon configuration
│   ├── neofetch/           # Custom Neofetch system info layout
│   ├── picom/              # Window compositor (blur, shadows, rounded corners)
│   ├── polybar/            # Dual Polybar bars, modules, colors, and Rofi scripts
│   ├── rofi/               # Global Rofi configuration and Nord theme
│   ├── ulauncher/          # Ulauncher themes and shortcuts
│   └── zed/                # Zed code editor settings and keymaps
├── .fonts/                 # Additional user TrueType/OpenType fonts
├── .local/share/
│   ├── flatpak/overrides/  # Global Flatpak theme & filesystem overrides
│   └── fonts/              # Iosevka Nerd Font, Feather, Material, Terminus fonts
├── _etc/                   # Maps to root /etc/ (LightDM & DNS configurations)
│   ├── lightdm/            # LightDM display manager & GTK greeter configs
│   └── resolv.conf         # NetworkManager DNS resolver config
├── _usr/                   # Maps to root /usr/ (systemd-boot configuration)
│   └── share/systemd/bootctl/arch.conf
├── Pictures/Wallpapers/    # Default desktop wallpapers
├── .bashrc                 # Bash shell configuration & IBus environment variables
├── .zshrc                  # Zsh + Oh My Zsh + Oh My Posh configuration
└── install.sh              # Interactive multi-distro automated setup & installer script
```

---

## 📦 Required Packages

### 1. Official Arch Linux Repository Packages (`pacman`)

Install all core components, utilities, audio/network applets, and fonts with a single command:

```bash
sudo pacman -S --needed \
  xorg-server xorg-xinit xorg-xprop xorg-xrandr \
  i3-wm i3status i3lock xss-lock dex \
  polybar rofi dmenu picom feh conky \
  alacritty thunar ranger neofetch htop \
  pulseaudio pulseaudio-alsa pavucontrol alsa-utils \
  playerctl mpd mpc \
  networkmanager network-manager-applet \
  brightnessctl xorg-xbacklight \
  maim xdotool xclip libnotify dunst \
  polkit-gnome lxappearance \
  ibus \
  lightdm lightdm-gtk-greeter \
  zsh git curl wget bc \
  papirus-icon-theme cantarell-fonts ttf-dejavu ttf-hack ttf-jetbrains-mono
```

*(Note: If you use **PipeWire** instead of PulseAudio, install `pipewire pipewire-pulse wireplumber pavucontrol` instead of `pulseaudio pulseaudio-alsa`.)*

### 2. AUR Packages (`yay` or `paru`)

Install optional themes, fonts, and applications from the Arch User Repository:

```bash
yay -S --needed \
  nordic-darker-theme \
  arc-gtk-theme \
  ttf-iosevka-nerd \
  rofi-emoji \
  ulauncher \
  oh-my-posh-bin \
  google-chrome
```

---

## 🚀 Installation & Setup Guide

### Option A: Automated Interactive Setup (Recommended — All Popular Distros)

The included [`install.sh`](install.sh) script automatically detects your Linux distribution (**Arch / Manjaro / EndeavourOS**, **Ubuntu / Debian / Linux Mint / Pop!_OS**, **Fedora / RHEL**, **openSUSE**, **Void Linux**), installs the required packages, backs up your existing dotfiles, sets up fonts/themes/configs, and prompts you before making system-level changes:

```bash
git clone https://github.com/hamadismail/i3-tweaks.git
cd i3-tweaks
chmod +x install.sh
./install.sh
```

> **Tip:** Run `./install.sh --yes` (or `-y`) to accept all default recommended prompts non-interactively.

---

### Option B: Manual Step-by-Step Installation

#### Step 1: Clone the Repository

```bash
git clone https://github.com/hamadismail/i3-tweaks.git
cd i3-tweaks
```

### Step 2: Back Up Existing Configurations (Optional)

```bash
mkdir -p ~/.config-backup
cp -r ~/.config/{i3,polybar,rofi,picom,alacritty,conky,gtk-3.0,neofetch} ~/.config-backup/ 2>/dev/null || true
```

### Step 3: Install User Configurations & Fonts

```bash
# Copy application configurations to ~/.config/
mkdir -p ~/.config
cp -r .config/* ~/.config/

# Copy fonts and Flatpak overrides to ~/.local/ and ~/.fonts/
mkdir -p ~/.local/share ~/.fonts ~/Pictures/Wallpapers ~/Pictures/Screenshots
cp -r .local/share/* ~/.local/share/
cp -r .fonts/* ~/.fonts/

# Copy wallpapers and shell configs
cp -r Pictures/Wallpapers/* ~/Pictures/Wallpapers/
cp .bashrc ~/.bashrc
cp .zshrc ~/.zshrc

# Ensure Polybar and Rofi scripts are executable
chmod +x ~/.config/polybar/launch.sh
chmod +x ~/.config/polybar/preview.sh
chmod +x ~/.config/polybar/scripts/*.sh
chmod +x ~/.config/polybar/scripts/checkupdates

# Refresh system font cache
fc-cache -fv
```

### Step 4: Apply Root System Configurations (`_etc` → `/etc` and `_usr` → `/usr`)

The `_etc` and `_usr` directories contain system-level configurations for `/etc` and `/usr`:

```bash
# 1. Copy LightDM and Greeter configurations to /etc/lightdm/
sudo cp -r _etc/lightdm/* /etc/lightdm/

# 2. (Optional) Copy DNS resolver configuration to /etc/resolv.conf
# sudo cp _etc/resolv.conf /etc/resolv.conf

# 3. (Optional) Copy systemd-boot Arch template to /usr/share/systemd/bootctl/
# Note: Edit PARTUUID and rootfstype in arch.conf to match your disk before using!
sudo mkdir -p /usr/share/systemd/bootctl
sudo cp _usr/share/systemd/bootctl/arch.conf /usr/share/systemd/bootctl/arch.conf
```

### Step 5: Enable System Services & Reload i3

```bash
# Enable Display Manager & NetworkManager
sudo systemctl enable lightdm.service
sudo systemctl enable --now NetworkManager.service

# If already inside an i3 session, reload i3 in-place:
i3-msg restart
```

---

## ⌨️ Keybindings Reference

> **`Mod`** is set to **`Mod4` (Super / Windows Key)**. **`Alt`** is **`Mod1`**.

### Applications & Launchers

| Keybinding | Action |
| :--- | :--- |
| `Mod + Enter` | Open Alacritty terminal (Tiled) |
| `Mod + Shift + Enter` | Open Alacritty terminal (Floating, centered) |
| `Mod + d` | Open Rofi Application Launcher |
| `Mod + Shift + d` | Open `dmenu` Launcher (Nord styled) |
| `Mod + Tab` | Open Rofi Window Switcher |
| `Mod + .` (`period`) | Open Rofi Emoji Picker |
| `Mod + b` | Launch Web Browser (`google-chrome-stable`) |
| `Mod + n` | Launch File Manager (`thunar`) |
| `Mod + c` | Open Polybar / Rofi Theme Style Switcher |
| `Mod + Shift + t` | Open Polybar / Rofi Accent Color Switcher |

### Window Focus & Navigation

| Keybinding | Action |
| :--- | :--- |
| `Mod + h / j / k / l` | Focus window Left / Down / Up / Right |
| `Mod + ← / ↓ / ↑ / →` | Focus window Left / Down / Up / Right |
| `Mod + Shift + h / j / k / l` | Move focused window Left / Down / Up / Right |
| `Mod + Shift + ← / ↓ / ↑ / →` | Move focused window Left / Down / Up / Right |
| `Mod + q` / `Alt + F4` | Close focused window |
| `Mod + a` / `Mod + z` | Focus parent / child container |

### Container Layouts, Splits & Scratchpad

| Keybinding | Action |
| :--- | :--- |
| `Mod + g` | Split horizontally |
| `Mod + v` | Split vertically |
| `Mod + t` | Toggle split orientation |
| `Mod + f` | Toggle fullscreen mode |
| `Mod + s` | Stacking layout |
| `Mod + w` | Tabbed layout |
| `Mod + e` | Toggle split layout |
| `Mod + Shift + Space` / `Mod + Shift + f` | Toggle floating / tiling for active window (and center) |
| `Mod + Space` | Switch focus between tiling and floating layers |
| `Mod + Shift + s` | Toggle sticky window (visible on all workspaces) |
| `Mod + Shift + -` (`minus`) | Move active window to Scratchpad |
| `Mod + -` (`minus`) | Show / cycle Scratchpad window |

### Workspaces

| Keybinding | Action |
| :--- | :--- |
| `Mod + 1 .. 0` | Switch to Workspace `1` – `10` |
| `Mod + Shift + 1 .. 0` | Move container to Workspace `1` – `10` and follow |
| `Mod + [` / `Mod + ]` | Cycle to Previous / Next workspace on current monitor |

### Resize & Gaps Modes

| Keybinding | Action |
| :--- | :--- |
| `Mod + r` | Enter **Resize Mode** (`h/j/k/l` or Arrows to resize, `Shift + h/j/k/l` for fine resize, `Esc`/`Enter` to exit) |
| `Mod + Shift + g` | Enter **Gaps Mode** (`o` outer, `i` inner, `h` horiz, `v` vert, `+`/`-`/`0` to adjust) |

### Screenshots (`maim` + `xclip`)

| Keybinding | Action |
| :--- | :--- |
| `Print` | Capture full screen to `~/Pictures/Screenshots/` |
| `Mod + Print` | Capture active window to `~/Pictures/Screenshots/` |
| `Shift + Print` | Capture selected area to `~/Pictures/Screenshots/` |
| `Ctrl + Print` | Copy full screen screenshot to clipboard |
| `Ctrl + Mod + Print` | Copy active window screenshot to clipboard |
| `Ctrl + Shift + Print` | Copy selected area screenshot to clipboard |

### Audio, Media & Brightness

| Keybinding | Action |
| :--- | :--- |
| `XF86AudioRaiseVolume` | Increase volume by `5%` |
| `XF86AudioLowerVolume` | Decrease volume by `5%` |
| `XF86AudioMute` | Toggle audio output mute |
| `XF86AudioMicMute` | Toggle microphone mute |
| `XF86AudioPlay` / `Pause` | Play / Pause media (`playerctl` / `mpc`) |
| `XF86AudioNext` / `Prev` | Next / Previous track (`playerctl` / `mpc`) |
| `XF86MonBrightnessUp` | Increase screen brightness by `5%` |
| `XF86MonBrightnessDown` | Decrease screen brightness by `5%` |

### Session & Power Management

| Keybinding | Action |
| :--- | :--- |
| `Mod + Shift + c` | Reload i3 configuration file |
| `Mod + Shift + r` | Restart i3 in-place (preserves session) |
| `Mod + x` | Lock screen immediately (`i3lock`) |
| `Mod + Shift + e` | Open Rofi Powermenu (Lock / Sleep / Logout / Restart / Shutdown) |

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
   flatpak --user override --env=GTK_THEME=Nordic-darker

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
   sudo pacman -S xdg-desktop-portal xdg-desktop-portal-gtk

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
