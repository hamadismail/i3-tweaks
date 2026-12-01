#!/usr/bin/env bash
# Crimson · (re)start waybar cleanly. Called on every sway reload.
# Waybar also live-reloads style.css on save (reload_style_on_change).

pkill -x waybar
for _ in $(seq 1 30); do
    pgrep -x waybar >/dev/null || break
    sleep 0.1
done

log="${XDG_STATE_HOME:-$HOME/.local/state}/crimson/waybar.log"
mkdir -p "${log%/*}"
exec waybar >"$log" 2>&1
