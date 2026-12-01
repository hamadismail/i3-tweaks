#!/usr/bin/env bash
# Crimson · emoji picker. Types the emoji into the focused window
# (rofimoji + wtype) and falls back to the rofi-emoji plugin.

pkill -x rofi && exit 0

if command -v rofimoji >/dev/null 2>&1; then
    exec rofimoji --selector rofi \
        --selector-args="-theme $HOME/.config/rofi/themes/menu.rasi" \
        --skin-tone neutral
fi

exec rofi -modi emoji -show emoji -theme ~/.config/rofi/themes/menu.rasi
