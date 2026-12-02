#!/usr/bin/env bash
# ┌────────────────────────────────────────────────────────────────────────────┐
# │  Crimson — Sway (Wayland) desktop installer                                │
# │  Author : Hamad Ismail (@hamadismail)                                      │
# │  Repo   : https://github.com/hamadismail/i3-tweaks                         │
# │                                                                            │
# │  ./install.sh            interactive                                       │
# │  ./install.sh --yes      accept the recommended answer for every question  │
# │  ./install.sh --dry-run  print what would happen, change nothing           │
# └────────────────────────────────────────────────────────────────────────────┘

set -u

# ══════════════════════════════════════════════════════════════════════════════
#  0. Output helpers
# ══════════════════════════════════════════════════════════════════════════════
R=$'\e[38;2;255;42;79m'; RD=$'\e[38;2;110;10;27m'; O=$'\e[38;2;255;107;53m'
G=$'\e[38;2;123;216;143m'; A=$'\e[38;2;255;179;71m'; M=$'\e[38;2;139;125;131m'
W=$'\e[38;2;232;226;228m'; B=$'\e[1m'; X=$'\e[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config-backup/crimson-$(date +%Y%m%d-%H%M%S)"
AUTO_YES=false
DRY_RUN=false

# When sourced (update.sh reuses the package lists and helpers below), skip
# argument parsing and main.
CRIMSON_SOURCED=false
[[ "${BASH_SOURCE[0]}" != "$0" ]] && CRIMSON_SOURCED=true

$CRIMSON_SOURCED || for arg in "$@"; do
    case "$arg" in
        -y|--yes)     AUTO_YES=true ;;
        -n|--dry-run) DRY_RUN=true ;;
        -h|--help)
            sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'
            exit 0 ;;
        *) echo "unknown option: $arg (see --help)"; exit 1 ;;
    esac
done

banner() {
    clear 2>/dev/null || true
    printf '%s' "$R"
    cat <<'EOF'
   ██████╗██████╗ ██╗███╗   ███╗███████╗ ██████╗ ███╗   ██╗
  ██╔════╝██╔══██╗██║████╗ ████║██╔════╝██╔═══██╗████╗  ██║
  ██║     ██████╔╝██║██╔████╔██║███████╗██║   ██║██╔██╗ ██║
  ██║     ██╔══██╗██║██║╚██╔╝██║╚════██║██║   ██║██║╚██╗██║
  ╚██████╗██║  ██║██║██║ ╚═╝ ██║███████║╚██████╔╝██║ ╚████║
   ╚═════╝╚═╝  ╚═╝╚═╝╚═╝     ╚═╝╚══════╝ ╚═════╝ ╚═╝  ╚═══╝
EOF
    printf '%s  // sway · wayland · red-on-black   %sby @hamadismail%s\n\n' "$M" "$RD" "$X"
}

info()  { printf '%s[·]%s %s\n' "$M" "$X" "$*"; }
ok()    { printf '%s[✓]%s %s\n' "$G" "$X" "$*"; }
warn()  { printf '%s[!]%s %s\n' "$A" "$X" "$*"; }
err()   { printf '%s[✗]%s %s\n' "$R" "$X" "$*"; }
step()  { printf '\n%s━━ %s%s%s %s\n' "$RD" "$R$B" "$*" "$X" "$RD━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$X"; }

# Run a command, or just print it in --dry-run mode
run() {
    if $DRY_RUN; then printf '%s  $ %s%s\n' "$M" "$*" "$X" >&2; return 0; fi
    "$@"
}

# confirm "Question?" Y|N   → returns 0 for yes
confirm() {
    local q="$1" def="${2:-Y}" hint reply
    if $AUTO_YES; then [[ "$def" =~ ^[Yy]$ ]]; return; fi
    [[ "$def" =~ ^[Yy]$ ]] && hint="[Y/n]" || hint="[y/N]"
    while true; do
        printf '%s[?]%s %s%s%s %s ' "$R" "$X" "$B" "$q" "$X" "$M$hint$X" >&2
        read -r reply
        reply="${reply:-$def}"
        case "$reply" in
            [Yy]*) return 0 ;;
            [Nn]*) return 1 ;;
        esac
    done
}

# choose "Question" default option1 option2 …  → echoes the chosen number
choose() {
    local q="$1" def="$2"; shift 2
    local i=1 reply
    if $AUTO_YES; then echo "$def"; return; fi
    printf '%s[?]%s %s%s%s\n' "$R" "$X" "$B" "$q" "$X" >&2
    for opt in "$@"; do printf '    %s%d)%s %s\n' "$R" "$i" "$X" "$opt" >&2; i=$((i + 1)); done
    printf '    %schoice [%s]:%s ' "$M" "$def" "$X" >&2
    read -r reply
    echo "${reply:-$def}"
}

# ══════════════════════════════════════════════════════════════════════════════
#  1. Distro detection
# ══════════════════════════════════════════════════════════════════════════════
DISTRO_FAMILY="unknown"; DISTRO_NAME="Linux"; PM=""

detect_distro() {
    if [[ -f /etc/os-release ]]; then
        # shellcheck disable=SC1091
        . /etc/os-release
        DISTRO_NAME="${PRETTY_NAME:-${NAME:-Linux}}"
        case "${ID:-} ${ID_LIKE:-}" in
            *arch*|*manjaro*|*endeavouros*|*garuda*|*cachyos*|*artix*) DISTRO_FAMILY=arch;   PM=pacman ;;
            *debian*|*ubuntu*|*mint*|*pop*|*kali*|*zorin*|*elementary*) DISTRO_FAMILY=debian; PM=apt ;;
            *fedora*|*rhel*|*centos*|*rocky*|*alma*|*nobara*)           DISTRO_FAMILY=fedora; PM=dnf ;;
            *suse*)                                                     DISTRO_FAMILY=suse;   PM=zypper ;;
            *void*)                                                     DISTRO_FAMILY=void;   PM=xbps ;;
        esac
    fi
}

# ══════════════════════════════════════════════════════════════════════════════
#  2. Packages
#     Each list is filtered against the repos, so a missing package is skipped
#     instead of aborting the whole install.
# ══════════════════════════════════════════════════════════════════════════════
PKGS_DEBIAN=(
    # compositor & session
    sway swaybg swayidle swaylock xwayland x11-xserver-utils
    waybar sway-notification-center swayosd
    rofi rofimoji wtype
    xdg-desktop-portal-wlr xdg-desktop-portal-gtk xdg-user-dirs xdg-utils libgtk-3-bin
    mate-polkit policykit-1-gnome gnome-keyring dex
    # capture & clipboard
    grim slurp swappy wf-recorder wl-clipboard cliphist hyprpicker imagemagick
    # hardware & media
    pipewire pipewire-pulse wireplumber pulseaudio-utils pavucontrol
    brightnessctl playerctl wlsunset autotiling
    network-manager network-manager-gnome blueman
    # apps & CLI
    foot foot-terminfo alacritty thunar thunar-archive-plugin file-roller imv mpv
    btop fastfetch starship eza bat fd-find fzf zoxide ripgrep jq libnotify-bin
    zsh git curl wget unzip fontconfig ibus
    # look & feel
    papirus-icon-theme bibata-cursor-theme adwaita-icon-theme gnome-themes-extra
    fonts-inter fonts-jetbrains-mono fonts-noto-color-emoji fonts-font-awesome
    nwg-look wdisplays qt6-wayland qtwayland5
)

PKGS_ARCH=(
    sway swaybg swayidle swaylock xorg-xwayland xorg-xrdb
    waybar swaync swayosd
    rofi rofimoji wtype
    xdg-desktop-portal-wlr xdg-desktop-portal-gtk xdg-user-dirs xdg-utils gtk3
    mate-polkit polkit-gnome gnome-keyring dex
    grim slurp swappy wf-recorder wl-clipboard cliphist hyprpicker imagemagick
    pipewire pipewire-pulse wireplumber pavucontrol
    brightnessctl playerctl wlsunset autotiling
    networkmanager network-manager-applet blueman
    foot alacritty thunar thunar-archive-plugin file-roller imv mpv
    btop fastfetch starship eza bat fd fzf zoxide ripgrep jq libnotify pacman-contrib
    zsh git curl wget unzip fontconfig ibus
    papirus-icon-theme adwaita-icon-theme gnome-themes-extra
    inter-font ttf-iosevka-nerd ttf-jetbrains-mono ttf-jetbrains-mono-nerd noto-fonts-emoji ttf-font-awesome
    nwg-look wdisplays qt5-wayland qt6-wayland
)
PKGS_ARCH_AUR=(bibata-cursor-theme-bin)

PKGS_FEDORA=(
    sway swaybg swayidle swaylock xorg-x11-server-Xwayland xrdb
    waybar SwayNotificationCenter swayosd
    rofi-wayland rofimoji wtype
    xdg-desktop-portal-wlr xdg-desktop-portal-gtk xdg-user-dirs xdg-utils gtk3
    mate-polkit polkit-gnome gnome-keyring dex-autostart
    grim slurp swappy wf-recorder wl-clipboard cliphist ImageMagick
    pipewire pipewire-pulseaudio wireplumber pavucontrol
    brightnessctl playerctl wlsunset autotiling
    NetworkManager network-manager-applet blueman
    foot alacritty thunar file-roller imv mpv
    btop fastfetch eza bat fd-find fzf zoxide ripgrep jq libnotify
    zsh git curl wget unzip fontconfig ibus
    papirus-icon-theme adwaita-icon-theme rsms-inter-fonts jetbrains-mono-fonts google-noto-emoji-fonts fontawesome-fonts-all
    nwg-look wdisplays qt5-qtwayland qt6-qtwayland
)

PKGS_SUSE=(
    sway swaybg swayidle swaylock xwayland waybar SwayNotificationCenter rofi-wayland wtype
    xdg-desktop-portal-wlr xdg-desktop-portal-gtk xdg-user-dirs xdg-utils polkit-gnome gnome-keyring
    grim slurp swappy wf-recorder wl-clipboard cliphist ImageMagick
    pipewire pipewire-pulseaudio wireplumber pavucontrol brightnessctl playerctl wlsunset autotiling
    NetworkManager NetworkManager-applet blueman
    foot alacritty thunar file-roller imv mpv btop fastfetch starship eza bat fd fzf zoxide ripgrep jq libnotify-tools
    zsh git curl wget unzip fontconfig ibus papirus-icon-theme inter-fonts jetbrains-mono-fonts noto-coloremoji-fonts nwg-look wdisplays
)

PKGS_VOID=(
    sway swaybg swayidle swaylock xorg-server-xwayland Waybar SwayNotificationCenter rofi rofimoji wtype
    xdg-desktop-portal-wlr xdg-desktop-portal-gtk xdg-user-dirs xdg-utils polkit-gnome gnome-keyring
    grim slurp swappy wf-recorder wl-clipboard cliphist ImageMagick
    pipewire wireplumber pavucontrol brightnessctl playerctl wlsunset autotiling
    NetworkManager network-manager-applet blueman
    foot alacritty Thunar file-roller imv mpv btop fastfetch starship eza bat fd fzf zoxide ripgrep jq libnotify
    zsh git curl wget unzip fontconfig ibus papirus-icon-theme font-inter font-awesome6 noto-fonts-emoji nwg-look wdisplays
)

pkg_available() {
    case "$PM" in
        apt)    apt-cache show "$1" >/dev/null 2>&1 ;;
        pacman) pacman -Si "$1" >/dev/null 2>&1 ;;
        zypper) zypper -q info "$1" 2>/dev/null | grep -q '^Name' ;;
        xbps)   xbps-query -R "$1" >/dev/null 2>&1 ;;
        *)      return 0 ;;
    esac
}

install_list() {
    local wanted=("$@") have=() missing=()
    info "Checking ${#wanted[@]} packages against your repositories…"
    if [[ "$PM" == "dnf" ]]; then
        have=("${wanted[@]}")      # dnf skips unknown names itself (see below)
    else
        for p in "${wanted[@]}"; do
            if pkg_available "$p"; then have+=("$p"); else missing+=("$p"); fi
        done
    fi
    ((${#missing[@]})) && warn "Not in your repos, skipped: ${missing[*]}"
    ((${#have[@]})) || return 0

    case "$PM" in
        apt)    run sudo apt-get install -y "${have[@]}" ;;
        pacman) run sudo pacman -Syu --needed --noconfirm "${have[@]}" ;;   # -Syu: no partial upgrades
        dnf)    run sudo dnf install -y --skip-unavailable "${have[@]}" \
                    || run sudo dnf install -y --setopt=strict=0 "${have[@]}" ;;
        zypper) run sudo zypper --non-interactive install --auto-agree-with-licenses "${have[@]}" ;;
        xbps)   run sudo xbps-install -Sy "${have[@]}" ;;
    esac || warn "Some packages failed to install; continuing."
}

AUR_HELPER=""
find_aur_helper() {
    command -v yay  >/dev/null 2>&1 && { AUR_HELPER=yay;  return; }
    command -v paru >/dev/null 2>&1 && { AUR_HELPER=paru; return; }
    if confirm "No AUR helper found. Build 'yay' now?" Y; then
        run sudo pacman -S --needed --noconfirm git base-devel
        local tmp; tmp="$(mktemp -d)"
        run git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin" \
            && (cd "$tmp/yay-bin" && run makepkg -si --noconfirm)
        rm -rf "$tmp"
        command -v yay >/dev/null 2>&1 && AUR_HELPER=yay
    fi
}

install_packages() {
    step "Packages"
    case "$DISTRO_FAMILY" in
        debian)
            run sudo apt-get update
            install_list "${PKGS_DEBIAN[@]}" ;;
        arch)
            install_list "${PKGS_ARCH[@]}"
            find_aur_helper
            if [[ -n "$AUR_HELPER" ]]; then
                run "$AUR_HELPER" -S --needed --noconfirm "${PKGS_ARCH_AUR[@]}" || warn "AUR packages failed."
                if confirm "Install SwayFX (sway + blur, shadows, rounded corners) from the AUR? It replaces sway." N; then
                    run "$AUR_HELPER" -S --needed swayfx || warn "SwayFX install failed; plain sway stays."
                fi
            fi ;;
        fedora) install_list "${PKGS_FEDORA[@]}" ;;
        suse)   install_list "${PKGS_SUSE[@]}" ;;
        void)   install_list "${PKGS_VOID[@]}" ;;
        *)      warn "Unknown distro: install sway, waybar, swaync, rofi (2.x), grim, slurp, wl-clipboard, cliphist, swaylock, swayidle yourself."
                return ;;
    esac

    # Starship isn't packaged everywhere
    if ! command -v starship >/dev/null 2>&1 && confirm "Starship prompt not found. Install it to ~/.local/bin?" Y; then
        run mkdir -p "$HOME/.local/bin"
        if $DRY_RUN; then run "curl -sS https://starship.rs/install.sh | sh -s -- -y -b ~/.local/bin"
        else curl -sS https://starship.rs/install.sh | sh -s -- -y -b "$HOME/.local/bin" || warn "Starship install failed."
        fi
    fi
}

# ══════════════════════════════════════════════════════════════════════════════
#  3. Dotfiles
# ══════════════════════════════════════════════════════════════════════════════
CONFIG_ITEMS=(sway waybar rofi swaync swayosd swaylock swayidle foot alacritty zsh fastfetch btop
              gtk-3.0 gtk-4.0 fontconfig xdg-desktop-portal starship.toml mpd)

install_dotfiles() {
    step "Backing up existing configs"
    local backed=false
    for item in "${CONFIG_ITEMS[@]}"; do
        if [[ -e "$HOME/.config/$item" ]]; then
            run mkdir -p "$BACKUP_DIR/.config"
            run cp -a "$HOME/.config/$item" "$BACKUP_DIR/.config/"
            backed=true
        fi
    done
    for f in .zshrc .bashrc; do
        [[ -f "$HOME/$f" ]] && { run mkdir -p "$BACKUP_DIR"; run cp -a "$HOME/$f" "$BACKUP_DIR/"; backed=true; }
    done
    $backed && ok "Backup → $BACKUP_DIR" || info "Nothing to back up."

    step "Installing configs, fonts & wallpapers"
    run mkdir -p "$HOME/.config" "$HOME/.local/share/fonts" "$HOME/.fonts" \
                 "$HOME/Pictures/Wallpapers" "$HOME/Pictures/Screenshots" "$HOME/Videos/Recordings"

    for item in "${CONFIG_ITEMS[@]}"; do
        [[ -e "$SCRIPT_DIR/.config/$item" ]] || continue
        if [[ -d "$SCRIPT_DIR/.config/$item" ]]; then
            run mkdir -p "$HOME/.config/$item"
            run cp -a "$SCRIPT_DIR/.config/$item/." "$HOME/.config/$item/"
        else
            run cp -a "$SCRIPT_DIR/.config/$item" "$HOME/.config/$item"
        fi
    done
    ok "Configs → ~/.config"

    run chmod +x "$HOME"/.config/sway/scripts/*.sh "$HOME"/.config/waybar/scripts/*.sh
    ok "Scripts marked executable"

    # SwayFX extras only when SwayFX is the installed sway
    if sway --version 2>/dev/null | grep -qi swayfx; then
        run cp "$SCRIPT_DIR/.config/sway/extras/swayfx.conf" "$HOME/.config/sway/config.d/90-swayfx.conf"
        ok "SwayFX detected → blur, shadows & rounded corners enabled"
    else
        run rm -f "$HOME/.config/sway/config.d/90-swayfx.conf"
    fi

    [[ -d "$SCRIPT_DIR/.local/share/fonts" ]] && run cp -a "$SCRIPT_DIR/.local/share/fonts/." "$HOME/.local/share/fonts/"
    [[ -d "$SCRIPT_DIR/.fonts" ]] && run cp -a "$SCRIPT_DIR/.fonts/." "$HOME/.fonts/"
    [[ -d "$SCRIPT_DIR/.local/share/flatpak" ]] && { run mkdir -p "$HOME/.local/share/flatpak"; run cp -a "$SCRIPT_DIR/.local/share/flatpak/." "$HOME/.local/share/flatpak/"; }
    run cp -a "$SCRIPT_DIR/Pictures/Wallpapers/." "$HOME/Pictures/Wallpapers/"
    command -v fc-cache >/dev/null 2>&1 && run fc-cache -f >/dev/null
    ok "Fonts & wallpapers installed"

    command -v xdg-user-dirs-update >/dev/null 2>&1 && run xdg-user-dirs-update
}

# ══════════════════════════════════════════════════════════════════════════════
#  4. Shell
# ══════════════════════════════════════════════════════════════════════════════
setup_shell() {
    step "Shell (zsh · fzf-tab · autosuggestions · syntax highlighting · starship)"
    if confirm "Install the Crimson zsh config (~/.zshrc + ~/.config/zsh) and .bashrc? Old ones are in the backup." Y; then
        if [[ ! -f "$HOME/.zshenv" ]]; then
            run cp "$SCRIPT_DIR/.zshenv" "$HOME/.zshenv"
        elif ! grep -q skip_global_compinit "$HOME/.zshenv"; then
            if $DRY_RUN; then run "append skip_global_compinit=1 to ~/.zshenv"
            else printf '\n# Crimson: ~/.config/zsh runs compinit itself\nskip_global_compinit=1\n' >> "$HOME/.zshenv"
            fi
        fi
        run cp "$SCRIPT_DIR/.zshrc" "$HOME/.zshrc"
        run cp "$SCRIPT_DIR/.bashrc" "$HOME/.bashrc"
        ok "Shell configs installed"
    fi

    command -v zsh >/dev/null 2>&1 || { warn "zsh not installed; skipping."; return; }

    # Plugins are cloned into ~/.local/share/zsh/plugins on first start;
    # do it now so the first terminal opens instantly.
    if command -v git >/dev/null 2>&1; then
        info "Fetching zsh plugins…"
        run zsh -i -c exit
        ok "zsh plugins ready (update later with: zplug-update)"
    fi

    [[ -d "$HOME/.oh-my-zsh" ]] && info "Oh My Zsh is no longer used; remove ~/.oh-my-zsh whenever you like."

    if [[ "${SHELL:-}" != *zsh ]] && confirm "Make zsh your login shell?" Y; then
        run chsh -s "$(command -v zsh)" || warn "chsh failed; run: chsh -s $(command -v zsh)"
    fi
}

# ══════════════════════════════════════════════════════════════════════════════
#  5. System files (_etc → /etc, _usr → /usr) & login manager
# ══════════════════════════════════════════════════════════════════════════════
# sys_install <mode> <src> <dst>: install a root-owned file, keeping a one-time
# backup (<dst>.crimson-bak) of whatever was there before.
sys_install() {
    local mode="$1" src="$2" dst="$3"
    if [[ -f "$dst" && ! -f "$dst.crimson-bak" ]] && ! cmp -s "$src" "$dst"; then
        run sudo cp -a "$dst" "$dst.crimson-bak"
        info "Backed up $dst → $dst.crimson-bak"
    fi
    run sudo install -Dm"$mode" "$src" "$dst"
}

setup_system() {
    step "System files"
    info "Repo folders starting with '_' map to the root filesystem: _etc → /etc, _usr → /usr"

    sys_install 755 "$SCRIPT_DIR/_usr/local/bin/sway-run" /usr/local/bin/sway-run
    sys_install 644 "$SCRIPT_DIR/_usr/share/wayland-sessions/sway-crimson.desktop" /usr/share/wayland-sessions/sway-crimson.desktop
    sys_install 644 "$SCRIPT_DIR/Pictures/Wallpapers/crimson.png" /usr/share/backgrounds/crimson.png
    ok "sway-run launcher + \"Sway (Crimson)\" session installed"

    local current_dm=""
    current_dm="$(systemctl show -p Id --value display-manager.service 2>/dev/null)"
    current_dm="${current_dm%.service}"
    info "Current login manager: ${current_dm:-none}"

    local c
    c="$(choose "Login screen" 1 \
        "Keep ${current_dm:-current} — pick \"Sway (Crimson)\" from its session menu (safe)" \
        "Switch to greetd + tuigreet — minimal red terminal login" \
        "Skip")"

    case "$c" in
        1)
            if [[ "$current_dm" == "lightdm" ]] && confirm "Apply the Crimson LightDM greeter theme?" Y; then
                sys_install 644 "$SCRIPT_DIR/_etc/lightdm/lightdm-gtk-greeter.conf" /etc/lightdm/lightdm-gtk-greeter.conf
                ok "LightDM greeter themed"
            fi ;;
        2)
            # Ask first. greetd's package tries to claim display-manager.service
            # on install, which fails noisily while another login manager owns it,
            # so the current one is disabled *before* greetd is installed.
            # The login manager greetd replaces (empty if greetd is already active)
            local prev_dm="$current_dm"
            [[ "$prev_dm" == "greetd" ]] && prev_dm=""
            local tg_pkg="tuigreet"
            [[ "$PM" == "pacman" ]] && tg_pkg="greetd-tuigreet"
            if ! command -v tuigreet >/dev/null 2>&1 && ! pkg_available "$tg_pkg"; then
                # e.g. Ubuntu 24.04 / Linux Mint 22 ship greetd but not tuigreet.
                # Switching anyway leaves a login screen that can't start.
                warn "tuigreet isn't packaged for ${DISTRO_NAME}. Keeping ${current_dm:-the current login manager}."
                info "Pick \"Sway (Crimson)\" from its session menu instead."
            elif ! { [[ -n "$prev_dm" ]] && warn "This disables $prev_dm and boots into tuigreet next time."
                     confirm "Set up greetd + tuigreet as the login screen?" N; }; then
                info "Login manager unchanged. Re-run the installer to switch later."
            else
                [[ -n "$prev_dm" ]] && run sudo systemctl disable "$prev_dm.service"
                install_list greetd "$tg_pkg"
                if ! $DRY_RUN && ! command -v tuigreet >/dev/null 2>&1; then
                    err "tuigreet failed to install. Restoring ${prev_dm:-the previous login manager}."
                    [[ -n "$prev_dm" ]] && run sudo systemctl enable --force "$prev_dm.service"
                    return 0
                fi
                local guser="greeter"
                id _greetd >/dev/null 2>&1 && guser="_greetd"
                sys_install 644 "$SCRIPT_DIR/_etc/greetd/config.toml" /etc/greetd/config.toml
                run sudo sed -i "s/^user = .*/user = \"$guser\"/" /etc/greetd/config.toml
                # Use the VT the distro's greetd.service owns (Conflicts=getty@ttyN):
                # 7 on Debian/Ubuntu, 1 on Arch. Sharing a VT with getty breaks the greeter.
                local gvt
                gvt="$(systemctl cat greetd.service 2>/dev/null | sed -n 's/^Conflicts=.*getty@tty\([0-9]\+\).*/\1/p' | head -n1)"
                gvt="${gvt:-7}"
                run sudo sed -i "s/^vt = .*/vt = $gvt/" /etc/greetd/config.toml
                info "greetd will run on tty$gvt"
                run sudo mkdir -p /var/cache/tuigreet
                run sudo chown "$guser:$guser" /var/cache/tuigreet
                run sudo systemctl enable --force greetd.service
                ok "greetd enabled (takes effect after reboot)"
                info "To undo: sudo systemctl disable greetd && sudo systemctl enable ${prev_dm:-lightdm}"
            fi ;;
        *) info "Login manager unchanged." ;;
    esac

    if [[ -f "$SCRIPT_DIR/_etc/resolv.conf" ]] && confirm "Copy custom DNS (_etc/resolv.conf → /etc/resolv.conf)? Usually not needed." N; then
        sys_install 644 "$SCRIPT_DIR/_etc/resolv.conf" /etc/resolv.conf
    fi
    if [[ -f "$SCRIPT_DIR/_usr/share/systemd/bootctl/arch.conf" ]] && confirm "Copy the systemd-boot template (_usr/share/systemd/bootctl/arch.conf)?" N; then
        sys_install 644 "$SCRIPT_DIR/_usr/share/systemd/bootctl/arch.conf" /usr/share/systemd/bootctl/arch.conf
    fi
}

setup_services() {
    step "Services"

    # Brightness keys: brightnessctl needs write access to the backlight,
    # which its udev rule grants to the "video" group.
    if compgen -G "/sys/class/backlight/*" >/dev/null && ! id -nG "$USER" | grep -qw video; then
        run sudo usermod -aG video "$USER" && ok "Added $USER to the video group (brightness keys; log out and back in)"
    fi

    # Timezone sanity: the clock follows /etc/localtime. If the old Debian
    # /etc/timezone record disagrees, someone changed one without the other.
    local tz_link tz_file
    tz_link="$(readlink -f /etc/localtime 2>/dev/null | sed 's#.*/zoneinfo/##')"
    tz_file="$(cat /etc/timezone 2>/dev/null)"
    info "Timezone: ${tz_link:-unknown} (change anytime: Super + Ctrl + t, or middle-click the clock)"
    if [[ -n "$tz_file" && -n "$tz_link" && "$tz_file" != "$tz_link" ]]; then
        warn "/etc/localtime says $tz_link but /etc/timezone says $tz_file."
        warn "Fix with: sudo timedatectl set-timezone <Region/City>   (e.g. $tz_file)"
    fi

    command -v systemctl >/dev/null 2>&1 || return
    systemctl list-unit-files NetworkManager.service >/dev/null 2>&1 \
        && run sudo systemctl enable --now NetworkManager.service && ok "NetworkManager enabled"
    if systemctl list-unit-files bluetooth.service >/dev/null 2>&1 && confirm "Enable Bluetooth?" Y; then
        run sudo systemctl enable --now bluetooth.service && ok "Bluetooth enabled"
    fi
}

# ══════════════════════════════════════════════════════════════════════════════
#  6. Main
# ══════════════════════════════════════════════════════════════════════════════
finish() {
    printf '\n%s┌──────────────────────────────────────────────────────────────┐%s\n' "$R" "$X"
    printf '%s│%s  %sCrimson is installed.%s                                       %s│%s\n' "$R" "$X" "$B$W" "$X" "$R" "$X"
    printf '%s└──────────────────────────────────────────────────────────────┘%s\n' "$R" "$X"
    cat <<EOF
  ${R}›${X} Log out, choose ${B}Sway (Crimson)${X} on the login screen
    (or run ${B}sway-run${X} from a TTY).
  ${R}›${X} ${B}Super + /${X}        searchable list of every shortcut
  ${R}›${X} ${B}Super + Enter${X}    terminal (foot) ${B}Super + d${X}  launcher
  ${R}›${X} ${B}Super + \`${X}        drop-down terminal
  ${R}›${X} ${B}Super + Shift + e${X} power menu    ${B}Super + x${X}  lock
  ${R}›${X} Logs: ~/.local/state/crimson/{sway,waybar}.log
  ${R}›${X} Later updates: ${B}./update.sh${X} (pulls and syncs only what changed)
EOF
    [[ -d "$BACKUP_DIR" ]] && printf '  %s›%s Previous configs: %s%s%s\n' "$R" "$X" "$A" "$BACKUP_DIR" "$X"
    if [[ -n "${SWAYSOCK:-}" ]] && ! $DRY_RUN; then
        swaymsg reload >/dev/null 2>&1 && printf '  %s›%s Sway reloaded.\n' "$R" "$X"
    fi
    echo
}

# Remember which commit was applied, so ./update.sh can sync only what changed.
STATE_FILE="${XDG_STATE_HOME:-$HOME/.local/state}/crimson/installed-commit"
record_installed_commit() {
    $DRY_RUN && return 0
    local rev
    rev="$(git -C "$SCRIPT_DIR" rev-parse HEAD 2>/dev/null)" || return 0
    mkdir -p "${STATE_FILE%/*}"
    printf '%s\n' "$rev" > "$STATE_FILE"
    printf '%s\n' "$SCRIPT_DIR" > "${STATE_FILE%/*}/repo"   # for settings → Update Crimson
}

main() {
    banner
    detect_distro
    $DRY_RUN && warn "DRY RUN: nothing will be changed."
    info "OS      : ${B}${DISTRO_NAME}${X} (${DISTRO_FAMILY}${PM:+, $PM})"
    info "Source  : ${B}${SCRIPT_DIR}${X}"

    if [[ $EUID -eq 0 ]]; then err "Run as your normal user (sudo is used when needed)."; exit 1; fi

    confirm "Install packages for ${DISTRO_NAME}?" Y && install_packages
    confirm "Install the Crimson configs, fonts & wallpapers?" Y && { install_dotfiles; record_installed_commit; }
    setup_shell
    confirm "Install system files (session launcher, login screen)? Needs sudo." Y && setup_system
    setup_services
    finish
}

$CRIMSON_SOURCED || main "$@"
