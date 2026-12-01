#!/usr/bin/env bash
# Crimson · lock screen. Styling lives in ~/.config/swaylock/config.
# Uses the blurred wallpaper rendered by wallpaper.sh when available.

pgrep -x swaylock >/dev/null && exit 0

playerctl -a pause >/dev/null 2>&1

img="${XDG_CACHE_HOME:-$HOME/.cache}/crimson/lock.png"
if [[ -f "$img" ]]; then
    exec swaylock --daemonize --image "$img" --scaling fill
else
    exec swaylock --daemonize
fi
