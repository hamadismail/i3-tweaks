#!/usr/bin/env bash
# Crimson · open the default web browser (xdg-settings), with fallbacks.

desktop="$(xdg-settings get default-web-browser 2>/dev/null)"
if [[ -n "$desktop" ]] && command -v gtk-launch >/dev/null 2>&1; then
    gtk-launch "${desktop%.desktop}" "$@" 2>/dev/null && exit 0
fi

for b in google-chrome-stable google-chrome firefox brave-browser chromium chromium-browser zen-browser librewolf; do
    command -v "$b" >/dev/null 2>&1 && exec "$b" "$@"
done

notify-send -a crimson -u critical "No browser found" "Install one or run: xdg-settings set default-web-browser <app>.desktop"
