#!/usr/bin/env bash
# Crimson · pending-updates counter for waybar (apt / pacman+AUR / dnf / zypper + flatpak).
#   updates.sh        JSON for waybar (module hidden when nothing is pending)
#   updates.sh run    upgrade everything in a terminal, then refresh the bar
# Counts come from the local package cache, so no root is needed.

count_native() {
    if command -v apt >/dev/null 2>&1; then
        echo "apt $(apt list --upgradable 2>/dev/null | grep -c '\[upgradable')"
    elif command -v checkupdates >/dev/null 2>&1; then
        local n aur=0
        n="$(checkupdates 2>/dev/null | wc -l)"
        if command -v yay >/dev/null 2>&1; then aur="$(yay -Qua 2>/dev/null | wc -l)"
        elif command -v paru >/dev/null 2>&1; then aur="$(paru -Qua 2>/dev/null | wc -l)"
        fi
        echo "pacman $((n + aur))"
    elif command -v dnf >/dev/null 2>&1; then
        echo "dnf $(dnf -q --cacheonly check-update 2>/dev/null | grep -cE '^[[:alnum:]]')"
    elif command -v zypper >/dev/null 2>&1; then
        echo "zypper $(zypper -q lu 2>/dev/null | grep -c '^v ')"
    else
        echo "none 0"
    fi
}

count_flatpak() {
    command -v flatpak >/dev/null 2>&1 || { echo 0; return; }
    flatpak remote-ls --updates --columns=application 2>/dev/null | grep -c .
}

if [[ "$1" == "run" ]]; then
    printf '\e[1;31m:: system upgrade\e[0m\n\n'
    if   command -v apt    >/dev/null 2>&1; then sudo apt update && sudo apt full-upgrade
    elif command -v yay    >/dev/null 2>&1; then yay -Syu
    elif command -v paru   >/dev/null 2>&1; then paru -Syu
    elif command -v pacman >/dev/null 2>&1; then sudo pacman -Syu
    elif command -v dnf    >/dev/null 2>&1; then sudo dnf upgrade --refresh
    elif command -v zypper >/dev/null 2>&1; then sudo zypper dup
    fi
    command -v flatpak >/dev/null 2>&1 && { printf '\n\e[1;31m:: flatpak\e[0m\n'; flatpak update; }
    pkill -RTMIN+10 -x waybar 2>/dev/null
    printf '\n\e[1;31m:: done\e[0m — press Enter to close'
    read -r _
    exit 0
fi

read -r mgr native <<<"$(count_native)"
fp="$(count_flatpak)"
total=$(( native + fp ))

if (( total == 0 )); then
    echo '{"text":"","class":"none"}'
else
    printf '{"text":"%s %s","tooltip":"%s: %s  ·  flatpak: %s\\nclick to upgrade","class":"pending"}\n' \
        $'\uf019' "$total" "$mgr" "$native" "$fp"
fi
