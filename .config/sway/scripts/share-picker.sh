#!/usr/bin/env bash
# Crimson · pick which screen to share (Zoom, Meet, Discord, OBS…).
# Called by xdg-desktop-portal-wlr (see ~/.config/xdg-desktop-portal-wlr/config)
# with one output name per line on stdin; prints the chosen one.
# One monitor: shared right away. Several: a rofi menu asks.

mapfile -t outs
(( ${#outs[@]} == 0 )) && exit 1
if (( ${#outs[@]} == 1 )); then
    printf '%s\n' "${outs[0]}"
    exit 0
fi

# label each output with its model so it's clear which screen is which
labels="$(swaymsg -t get_outputs -r 2>/dev/null)"
for o in "${outs[@]}"; do
    desc="$(jq -r --arg n "$o" '.[] | select(.name == $n) | "\(.make) \(.model) · \(.current_mode.width)x\(.current_mode.height)"' <<<"$labels" 2>/dev/null)"
    printf '%s\t%s\n' "$o" "${desc:-$o}"
done | rofi -dmenu -i -p "share" -mesg "Pick the screen to share" \
        -display-columns 1,2 -display-column-separator $'\t' \
        -theme ~/.config/rofi/themes/menu.rasi -theme-str 'window { width: 520px; }' |
    cut -f1
