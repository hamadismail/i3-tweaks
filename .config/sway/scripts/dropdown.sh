#!/usr/bin/env bash
# Crimson · Quake-style drop-down terminal living in the scratchpad.
# First press spawns it, later presses show/hide it.

id="dropdown_term"

if swaymsg -t get_tree | jq -e --arg id "$id" '.. | objects | select(.app_id? == $id)' >/dev/null; then
    swaymsg "[app_id=\"$id\"] scratchpad show, resize set 80 ppt 55 ppt, move position center" >/dev/null 2>&1
else
    exec ~/.config/sway/scripts/term.sh --dropdown
fi
