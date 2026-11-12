#!/usr/bin/env bash
# ┌────────────────────────────────────────────────────────────────────────────┐
# │  i3-tweaks — Automated Multi-Distro Setup & Installer Script               │
# │  Author  : Hamad Ismail (@hamadismail)                                     │
# │  Mail    : hamad.ismail.gub@gmail.com                                      │
# │  Repo    : https://github.com/hamadismail/i3-tweaks                        │
# └────────────────────────────────────────────────────────────────────────────┘

set -u

# ==============================================================================
# 1. COLORS, FORMATTING & LOGGING HELPERS
# ==============================================================================
BOLD="\033[1m"
DIM="\033[2m"
RED="\033[1;31m"
GREEN="\033[1;32m"
YELLOW="\033[1;33m"
BLUE="\033[1;34m"
MAGENTA="\033[1;35m"
CYAN="\033[1;36m"
RESET="\033[0m"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"
AUTO_YES=false

for arg in "$@"; do
    case "$arg" in
        -y|--yes)
            AUTO_YES=true
            ;;
        -h|--help)
            echo -e "${BOLD}${CYAN}i3-tweaks Installer${RESET}"
            echo -e "Usage: ./install.sh [OPTIONS]"
            echo -e ""
            echo -e "Options:"
            echo -e "  -y, --yes    Accept default recommended prompts non-interactively"
            echo -e "  -h, --help   Show this help message"
            exit 0
            ;;
    esac
done

print_banner() {
    clear 2>/dev/null || true
    echo -e "${CYAN}"
    cat << "EOF"
  ┌──────────────────────────────────────────────────────────────────────┐
  │   _ _____      _                     _                               │
  │  (_)___ /     | |_ __      _____  __| |ks                            │
  │  | | |_ \ ____| __|\ \ /\ / / _ \/ _` | |/ / __|                     │
  │  | |___) |____| |_  \ V  V /  __/ (_| |   <\__ \                     │
  │  |_|____/      \__|  \_/\_/ \___|\__,_|_|\_\___/                     │
  │                                                                      │
  │  Nordic Dark i3wm Desktop Environment Installer                      │
  │  Created by Hamad Ismail (@hamadismail)                              │
  └──────────────────────────────────────────────────────────────────────┘
EOF
    echo -e "${RESET}"
}

info()    { echo -e "${BLUE}[INFO]${RESET} $1"; }
success() { echo -e "${GREEN}[OK]${RESET}   $1"; }
warn()    { echo -e "${YELLOW}[WARN]${RESET} $1"; }
error()   { echo -e "${RED}[ERR]${RESET}  $1"; }
step()    { echo -e "\n${MAGENTA}==> ${BOLD}$1${RESET}"; }

# Interactive Yes/No prompt helper
# Usage: confirm "Question?" "Y" (default Yes) or confirm "Question?" "N" (default No)
confirm() {
    local prompt_text="$1"
    local default_ans="${2:-Y}"

    if [[ "$AUTO_YES" == true ]]; then
        [[ "$default_ans" =~ ^[Yy]$ ]] && return 0 || return 1
    fi

    local yn_hint="[Y/n]"
    [[ "$default_ans" =~ ^[Nn]$ ]] && yn_hint="[y/N]"

    while true; do
        echo -ne "${CYAN}[?]${RESET} ${BOLD}${prompt_text}${RESET} ${yn_hint}: "
        read -r reply
        reply="${reply:-$default_ans}"
        case "$reply" in
            [Yy]* ) return 0 ;;
            [Nn]* ) return 1 ;;
            * ) echo -e "${YELLOW}    Please answer y (yes) or n (no).${RESET}" ;;
        esac
    done
}

# ==============================================================================
# 2. DETECT LINUX DISTRIBUTION
# ==============================================================================
DISTRO_FAMILY="unknown"
DISTRO_NAME="Unknown Linux"
DISTRO_ID="unknown"

detect_distro() {
    if [[ -f /etc/os-release ]]; then
        # shellcheck disable=SC1091
        . /etc/os-release
        DISTRO_NAME="${PRETTY_NAME:-${NAME:-Linux}}"
        DISTRO_ID="${ID:-unknown}"
        local id_like="${ID_LIKE:-}"

        case "$DISTRO_ID $id_like" in
            *arch*|*manjaro*|*endeavouros*|*garuda*|*artix*|*cachyos*)
                DISTRO_FAMILY="arch"
                ;;
            *ubuntu*|*debian*|*linuxmint*|*pop*|*kali*|*elementary*|*zorin*|*parrot*|*raspbian*)
                DISTRO_FAMILY="debian"
                ;;
            *fedora*|*rhel*|*centos*|*rocky*|*almalinux*|*nobara*)
                DISTRO_FAMILY="fedora"
                ;;
            *suse*|*opensuse*)
                DISTRO_FAMILY="suse"
                ;;
            *void*)
                DISTRO_FAMILY="void"
                ;;
            *)
                DISTRO_FAMILY="unknown"
                ;;
        esac
    fi
}

# ==============================================================================
# 3. MULTI-DISTRO PACKAGE INSTALLATION
# ==============================================================================

install_arch_packages() {
    step "Installing Official Arch Linux Packages via pacman"
    local pkgs=(
        xorg-server xorg-xinit xorg-xprop xorg-xrandr
        i3-wm i3status i3lock xss-lock dex
        polybar rofi dmenu picom feh conky
        alacritty thunar ranger neofetch htop
        pavucontrol alsa-utils playerctl mpd mpc
        networkmanager network-manager-applet
        brightnessctl xorg-xbacklight
        maim xdotool xclip libnotify dunst
        polkit-gnome lxappearance ibus
        lightdm lightdm-gtk-greeter
        zsh git curl wget bc
        papirus-icon-theme cantarell-fonts ttf-dejavu ttf-hack ttf-jetbrains-mono
    )

    # Check if PipeWire is active vs PulseAudio
    if pacman -Qq pipewire-pulse >/dev/null 2>&1 || pgrep -x pipewire >/dev/null 2>&1; then
        info "Detected PipeWire audio server; keeping PipeWire packages."
        pkgs+=(pipewire pipewire-pulse wireplumber)
    else
        if confirm "Install PulseAudio (or choose 'n' to use PipeWire instead)?" "Y"; then
            pkgs+=(pulseaudio pulseaudio-alsa)
        else
            pkgs+=(pipewire pipewire-pulse wireplumber)
        fi
    fi

    sudo pacman -Syu --needed "${pkgs[@]}" || warn "Some pacman packages could not be installed; continuing..."

    # AUR Packages Prompt
    step "Optional AUR Packages (Themes, Fonts & Extras)"
    echo -e "  ${DIM}Suggested AUR packages: nordic-darker-theme, arc-gtk-theme, ttf-iosevka-nerd, rofi-emoji, ulauncher, oh-my-posh-bin, google-chrome${RESET}"
    if confirm "Would you like to install optional AUR packages?" "Y"; then
        local aur_helper=""
        if command -v yay >/dev/null 2>&1; then
            aur_helper="yay"
        elif command -v paru >/dev/null 2>&1; then
            aur_helper="paru"
        else
            warn "No AUR helper (yay/paru) found."
            if confirm "Would you like to build and install 'yay' now?" "Y"; then
                sudo pacman -S --needed git base-devel
                local tmp_yay
                tmp_yay="$(mktemp -d)"
                git clone https://aur.archlinux.org/yay-bin.git "$tmp_yay/yay-bin" && \
                    (cd "$tmp_yay/yay-bin" && makepkg -si --noconfirm)
                rm -rf "$tmp_yay"
                command -v yay >/dev/null 2>&1 && aur_helper="yay"
            fi
        fi

        if [[ -n "$aur_helper" ]]; then
            local aur_pkgs=(
                nordic-darker-theme
                arc-gtk-theme
                ttf-iosevka-nerd
                rofi-emoji
                ulauncher
                oh-my-posh-bin
            )
            if confirm "Also install Google Chrome (google-chrome) from AUR?" "N"; then
                aur_pkgs+=(google-chrome)
            fi
            "$aur_helper" -S --needed "${aur_pkgs[@]}" || warn "Some AUR packages failed to install."
        fi
    fi
}

install_debian_packages() {
    step "Installing Packages for Debian / Ubuntu Family via apt"
    sudo apt-get update -y

    local pkgs=(
        xorg x11-xserver-utils x11-utils
        i3 i3status i3lock xss-lock dex
        polybar rofi suckless-tools picom feh conky-all
        thunar ranger htop
        pulseaudio-utils pavucontrol alsa-utils
        playerctl mpd mpc
        network-manager network-manager-gnome
        brightnessctl xbacklight
        maim xdotool xclip libnotify-bin dunst
        policykit-1-gnome lxappearance ibus
        lightdm lightdm-gtk-greeter
        zsh git curl wget bc unzip fontconfig
        papirus-icon-theme arc-theme
        fonts-cantarell fonts-dejavu fonts-hack fonts-jetbrains-mono
    )

    # Install available packages resiliently
    local installable=()
    for pkg in "${pkgs[@]}"; do
        if apt-cache show "$pkg" >/dev/null 2>&1; then
            installable+=("$pkg")
        else
            warn "Package '$pkg' not found in apt cache, skipping..."
        fi
    done

    sudo apt-get install -y "${installable[@]}" || warn "Some apt packages encountered issues."

    # Handle Alacritty & Neofetch/Fastfetch on Ubuntu/Debian
    if ! command -v alacritty >/dev/null 2>&1; then
        if apt-cache show alacritty >/dev/null 2>&1; then
            sudo apt-get install -y alacritty || true
        else
            warn "Alacritty is not in your default apt repositories."
            info "Suggestion: Install Alacritty via PPA (sudo add-apt-repository ppa:aslatter/ppa) or Cargo (cargo install alacritty)."
        fi
    fi

    if apt-cache show neofetch >/dev/null 2>&1; then
        sudo apt-get install -y neofetch || true
    elif apt-cache show fastfetch >/dev/null 2>&1; then
        info "Installing 'fastfetch' (modern replacement for neofetch on newer Debian/Ubuntu)..."
        sudo apt-get install -y fastfetch || true
    fi
}

install_fedora_packages() {
    step "Installing Packages for Fedora / RHEL Family via dnf"
    local pkgs=(
        xorg-x11-server-Xorg xorg-x11-xinit xprop xrandr
        i3 i3status i3lock xss-lock dex-autostart
        polybar rofi dmenu picom feh conky
        alacritty thunar ranger htop
        pulseaudio-utils pavucontrol alsa-utils
        playerctl mpd mpc
        NetworkManager network-manager-applet
        brightnessctl xbacklight
        maim xdotool xclip libnotify dunst
        polkit-gnome lxappearance ibus
        lightdm lightdm-gtk
        zsh git curl wget bc unzip fontconfig
        papirus-icon-theme arc-theme
        abattis-cantarell-fonts dejavu-sans-mono-fonts jetbrains-mono-fonts
    )

    sudo dnf install -y --skip-unavailable "${pkgs[@]}" || sudo dnf install -y "${pkgs[@]}" || warn "Some dnf packages could not be installed."
}

install_suse_packages() {
    step "Installing Packages for openSUSE via zypper"
    local pkgs=(
        xorg-x11-server xinit xprop xrandr
        i3 i3status i3lock xss-lock dex
        polybar rofi dmenu picom feh conky
        alacritty thunar ranger htop
        pulseaudio-utils pavucontrol alsa-utils
        playerctl mpd mpc
        NetworkManager NetworkManager-applet
        brightnessctl xbacklight
        maim xdotool xclip libnotify-tools dunst
        polkit-gnome lxappearance ibus
        lightdm lightdm-gtk-greeter
        zsh git curl wget bc unzip fontconfig
        papirus-icon-theme
        cantarell-fonts dejavu-fonts hack-fonts jetbrains-mono-fonts
    )

    sudo zypper --non-interactive install --auto-agree-with-licenses "${pkgs[@]}" || warn "Some zypper packages could not be installed."
}

install_void_packages() {
    step "Installing Packages for Void Linux via xbps-install"
    local pkgs=(
        xorg xinit xprop xrandr
        i3 i3status i3lock xss-lock dex
        polybar rofi dmenu picom feh conky
        alacritty Thunar ranger htop
        pulseaudio-utils pavucontrol alsa-utils
        playerctl mpd mpc
        NetworkManager network-manager-applet
        brightnessctl xbacklight
        maim xdotool xclip libnotify dunst
        polkit-gnome lxappearance ibus
        lightdm lightdm-gtk3-greeter
        zsh git curl wget bc unzip fontconfig
        papirus-icon-theme cantarell-fonts dejavu-fonts-ttf font-hack-ttf
    )
    sudo xbps-install -Sy "${pkgs[@]}" || warn "Some xbps packages could not be installed."
}

# ==============================================================================
# 4. NORDIC GTK THEME INSTALLER (FOR NON-ARCH DISTROS OR IF MISSING)
# ==============================================================================
install_nordic_theme() {
    if [[ -d /usr/share/themes/Nordic-darker ]] || [[ -d "$HOME/.themes/Nordic-darker" ]]; then
        success "Nordic-darker GTK theme is already installed."
        return 0
    fi

    if confirm "Install 'Nordic-darker' GTK theme to ~/.themes for matching GTK window appearance?" "Y"; then
        mkdir -p "$HOME/.themes"
        info "Cloning Nordic-darker GTK theme..."
        if git clone --depth 1 https://github.com/EliverLara/Nordic.git "$HOME/.themes/Nordic-darker" 2>/dev/null; then
            success "Installed Nordic-darker GTK theme to ~/.themes/Nordic-darker"
        else
            warn "Could not clone Nordic theme from GitHub. You can install it later via your package manager."
        fi
    fi
}

# ==============================================================================
# 5. BACKUP & COPY USER DOTFILES (.config, .local, .fonts, Pictures)
# ==============================================================================
setup_dotfiles() {
    step "Backing Up Existing Configurations"
    local dirs_to_backup=(i3 polybar rofi picom alacritty conky gtk-3.0 neofetch feh mpd ulauncher zed)
    local backed_up=false

    for d in "${dirs_to_backup[@]}"; do
        if [[ -d "$HOME/.config/$d" ]]; then
            mkdir -p "$BACKUP_DIR/.config"
            cp -r "$HOME/.config/$d" "$BACKUP_DIR/.config/"
            backed_up=true
        fi
    done

    for f in .bashrc .zshrc; do
        if [[ -f "$HOME/$f" ]]; then
            mkdir -p "$BACKUP_DIR"
            cp "$HOME/$f" "$BACKUP_DIR/$f"
            backed_up=true
        fi
    done

    if [[ "$backed_up" == true ]]; then
        success "Existing configurations backed up to: $BACKUP_DIR"
    else
        info "No conflicting existing configs found to back up."
    fi

    step "Installing i3-tweaks User Configurations & Fonts"
    mkdir -p "$HOME/.config" "$HOME/.local/share" "$HOME/.fonts" "$HOME/Pictures/Wallpapers" "$HOME/Pictures/Screenshots"

    # Copy .config
    cp -r "$SCRIPT_DIR/.config/"* "$HOME/.config/"
    success "Copied .config/* -> ~/.config/"

    # Copy .local/share (fonts & flatpak overrides)
    if [[ -d "$SCRIPT_DIR/.local/share" ]]; then
        cp -r "$SCRIPT_DIR/.local/share/"* "$HOME/.local/share/"
        success "Copied .local/share/* -> ~/.local/share/"
    fi

    # Copy .fonts
    if [[ -d "$SCRIPT_DIR/.fonts" ]]; then
        cp -r "$SCRIPT_DIR/.fonts/"* "$HOME/.fonts/"
        success "Copied .fonts/* -> ~/.fonts/"
    fi

    # Copy Wallpapers
    if [[ -d "$SCRIPT_DIR/Pictures/Wallpapers" ]]; then
        cp -r "$SCRIPT_DIR/Pictures/Wallpapers/"* "$HOME/Pictures/Wallpapers/"
        success "Copied Wallpapers -> ~/Pictures/Wallpapers/"
    fi

    # Make all Polybar & Rofi scripts executable
    chmod +x "$HOME/.config/polybar/launch.sh" 2>/dev/null || true
    chmod +x "$HOME/.config/polybar/preview.sh" 2>/dev/null || true
    chmod +x "$HOME/.config/polybar/scripts/"*.sh 2>/dev/null || true
    chmod +x "$HOME/.config/polybar/scripts/checkupdates" 2>/dev/null || true
    success "Set executable permissions on Polybar & Rofi scripts"

    # Adapt browser command in i3/Polybar if google-chrome-stable is not installed
    if ! command -v google-chrome-stable >/dev/null 2>&1; then
        local detected_browser=""
        for b in google-chrome chromium chromium-browser brave-browser firefox; do
            if command -v "$b" >/dev/null 2>&1; then
                detected_browser="$b"
                break
            fi
        done
        if [[ -n "$detected_browser" ]]; then
            info "Note: 'google-chrome-stable' not found, but '$detected_browser' is installed."
            if confirm "Update default browser in ~/.config/i3/config to '$detected_browser'?" "Y"; then
                sed -i "s/set \$browser google-chrome-stable/set \$browser $detected_browser/g" "$HOME/.config/i3/config"
                success "Updated default browser in i3 config to '$detected_browser'."
            fi
        fi
    fi

    # Refresh font cache
    if command -v fc-cache >/dev/null 2>&1; then
        info "Refreshing system font cache..."
        fc-cache -f >/dev/null 2>&1
        success "Font cache updated."
    fi
}

# ==============================================================================
# 6. SHELL CONFIGURATION (.bashrc, .zshrc, Oh My Zsh, Oh My Posh)
# ==============================================================================
setup_shell() {
    step "Shell Configuration (Bash, Zsh, Oh My Zsh & Oh My Posh)"

    if confirm "Copy .bashrc and .zshrc to your home directory ($HOME)?" "Y"; then
        cp "$SCRIPT_DIR/.bashrc" "$HOME/.bashrc"
        cp "$SCRIPT_DIR/.zshrc" "$HOME/.zshrc"
        success "Installed ~/.bashrc and ~/.zshrc"
    fi

    if command -v zsh >/dev/null 2>&1; then
        if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
            if confirm "Install Oh My Zsh and zsh-autosuggestions / zsh-syntax-highlighting plugins?" "Y"; then
                RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" || warn "Oh My Zsh installation skipped."
            fi
        fi

        if [[ -d "$HOME/.oh-my-zsh" ]]; then
            local zsh_custom="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
            if [[ ! -d "$zsh_custom/plugins/zsh-autosuggestions" ]]; then
                info "Installing zsh-autosuggestions plugin..."
                git clone --depth 1 https://github.com/zsh-users/zsh-autosuggestions "$zsh_custom/plugins/zsh-autosuggestions" 2>/dev/null || true
            fi
            if [[ ! -d "$zsh_custom/plugins/zsh-syntax-highlighting" ]]; then
                info "Installing zsh-syntax-highlighting plugin..."
                git clone --depth 1 https://github.com/zsh-users/zsh-syntax-highlighting.git "$zsh_custom/plugins/zsh-syntax-highlighting" 2>/dev/null || true
            fi
            success "Oh My Zsh plugins verified."
        fi

        if ! command -v oh-my-posh >/dev/null 2>&1; then
            if confirm "Install Oh My Posh prompt binary to ~/.local/bin?" "Y"; then
                mkdir -p "$HOME/.local/bin"
                curl -s https://ohmyposh.dev/install.sh | bash -s -- -d "$HOME/.local/bin" || warn "Could not download Oh My Posh."
            fi
        fi

        if [[ "$SHELL" != *"zsh"* ]]; then
            if confirm "Change your default login shell to Zsh?" "Y"; then
                chsh -s "$(command -v zsh)" || warn "Could not change default shell automatically. Run: chsh -s $(command -v zsh)"
            fi
        fi
    fi
}

# ==============================================================================
# 7. ROOT SYSTEM CONFIGURATIONS (_etc -> /etc and _usr -> /usr)
# ==============================================================================
setup_root_configs() {
    step "System-Level Configurations (_etc -> /etc and _usr -> /usr)"
    echo -e "  ${DIM}In this repository, '_etc' maps to '/etc' and '_usr' maps to '/usr'.${RESET}"

    if [[ -d "$SCRIPT_DIR/_etc/lightdm" ]]; then
        if confirm "Copy LightDM & GTK Greeter configuration (_etc/lightdm/* -> /etc/lightdm/)?" "Y"; then
            sudo mkdir -p /etc/lightdm
            sudo cp -r "$SCRIPT_DIR/_etc/lightdm/"* /etc/lightdm/
            success "Copied LightDM configuration to /etc/lightdm/"
        fi
    fi

    if [[ -f "$SCRIPT_DIR/_etc/resolv.conf" ]]; then
        if confirm "Copy custom DNS resolver config (_etc/resolv.conf -> /etc/resolv.conf)? (Recommended: N unless needed)" "N"; then
            sudo cp "$SCRIPT_DIR/_etc/resolv.conf" /etc/resolv.conf
            success "Copied /etc/resolv.conf"
        fi
    fi

    if [[ -f "$SCRIPT_DIR/_usr/share/systemd/bootctl/arch.conf" ]]; then
        if confirm "Copy systemd-boot template (_usr/share/systemd/bootctl/arch.conf -> /usr/share/systemd/bootctl/)?" "N"; then
            sudo mkdir -p /usr/share/systemd/bootctl
            sudo cp "$SCRIPT_DIR/_usr/share/systemd/bootctl/arch.conf" /usr/share/systemd/bootctl/arch.conf
            success "Copied /usr/share/systemd/bootctl/arch.conf"
        fi
    fi
}

# ==============================================================================
# 8. SYSTEM SERVICES & LIVE RELOAD
# ==============================================================================
finalize_setup() {
    step "System Services & Session Finalization"

    if command -v systemctl >/dev/null 2>&1; then
        if confirm "Enable and start NetworkManager service?" "Y"; then
            sudo systemctl enable --now NetworkManager.service 2>/dev/null || true
            success "NetworkManager service enabled."
        fi

        if confirm "Enable LightDM display manager service on boot?" "N"; then
            sudo systemctl enable lightdm.service 2>/dev/null || warn "Could not enable lightdm (another display manager may be active)."
        fi
    fi

    if pgrep -x i3 >/dev/null 2>&1; then
        if confirm "You are currently running i3. Reload i3 and Polybar now to apply changes?" "Y"; then
            i3-msg restart >/dev/null 2>&1 || true
            success "i3 reloaded in-place!"
        fi
    fi

    echo -e "\n${GREEN}┌──────────────────────────────────────────────────────────────────────┐${RESET}"
    echo -e "${GREEN}│  🎉 i3-tweaks Setup Completed Successfully!                          │${RESET}"
    echo -e "${GREEN}└──────────────────────────────────────────────────────────────────────┘${RESET}"
    echo -e "  ${BOLD}Quick Tips:${RESET}"
    echo -e "  • Press ${CYAN}Mod + Enter${RESET} to launch Alacritty terminal (${CYAN}Mod + Shift + Enter${RESET} for floating)."
    echo -e "  • Press ${CYAN}Mod + d${RESET} or ${CYAN}Ctrl + Space${RESET} to open the Rofi Application Launcher."
    echo -e "  • Press ${CYAN}Mod + c${RESET} to switch Polybar/Rofi themes, or ${CYAN}Mod + Shift + e${RESET} for Powermenu."
    echo -e "  • Press ${CYAN}Mod + Shift + r${RESET} anytime inside i3 to restart i3 in-place."
    if [[ -d "$BACKUP_DIR" ]]; then
        echo -e "  • Previous configs were safely backed up to: ${YELLOW}${BACKUP_DIR}${RESET}"
    fi
    echo ""
}

# ==============================================================================
# MAIN EXECUTION FLOW
# ==============================================================================
main() {
    print_banner
    detect_distro

    info "Detected OS     : ${BOLD}${DISTRO_NAME}${RESET}"
    info "Distro Family   : ${BOLD}${DISTRO_FAMILY}${RESET}"
    info "Repository Path : ${BOLD}${SCRIPT_DIR}${RESET}"
    echo ""

    # 1. Package Installation
    if confirm "Do you want to install required packages for ${DISTRO_NAME}?" "Y"; then
        case "$DISTRO_FAMILY" in
            arch)
                install_arch_packages
                ;;
            debian)
                install_debian_packages
                ;;
            fedora)
                install_fedora_packages
                ;;
            suse)
                install_suse_packages
                ;;
            void)
                install_void_packages
                ;;
            *)
                warn "Unsupported or unrecognized distribution family (${DISTRO_ID})."
                echo -e "  Please choose a package manager compatible with your system:"
                echo -e "    1) pacman (Arch / Manjaro)"
                echo -e "    2) apt    (Ubuntu / Debian / Mint / Pop!_OS)"
                echo -e "    3) dnf    (Fedora / RHEL)"
                echo -e "    4) zypper (openSUSE)"
                echo -e "    5) xbps   (Void Linux)"
                echo -e "    6) Skip package installation"
                echo -ne "${CYAN}[?]${RESET} Select option [1-6]: "
                read -r pm_choice
                case "$pm_choice" in
                    1) install_arch_packages ;;
                    2) install_debian_packages ;;
                    3) install_fedora_packages ;;
                    4) install_suse_packages ;;
                    5) install_void_packages ;;
                    *) info "Skipping package installation." ;;
                esac
                ;;
        esac
    else
        info "Skipped package installation."
    fi

    # 2. Nordic GTK theme check
    install_nordic_theme

    # 3. Dotfiles & Fonts Setup
    if confirm "Install i3, Polybar, Rofi, Alacritty, Picom, Conky configs and fonts?" "Y"; then
        setup_dotfiles
    else
        info "Skipped dotfiles installation."
    fi

    # 4. Shell Setup
    setup_shell

    # 5. Root System Configs (_etc and _usr)
    setup_root_configs

    # 6. Finalize & Services
    finalize_setup
}

main "$@"
