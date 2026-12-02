#!/usr/bin/env bash
# Crimson · which open windows run through XWayland (and so look blurry at a
# fractional scale like 1.25), with the usual reason for each.

R=$'\e[38;2;255;42;79m'; G=$'\e[38;2;123;216;143m'; A=$'\e[38;2;255;179;71m'; M=$'\e[38;2;139;125;131m'; X=$'\e[0m'

scale="$(swaymsg -t get_outputs -r | jq -r '[.[] | select(.focused) | .scale][0]')"
printf '%sscale %s%s  (XWayland apps are only blurry at fractional scales)\n\n' "$M" "$scale" "$X"

swaymsg -t get_tree -r | jq -r '.. | select(.pid? and .shell?) | [.shell, (.app_id // .window_properties.class // "?"), (.pid|tostring)] | @tsv' |
while IFS=$'\t' read -r shell app pid; do
    if [[ "$shell" != xwayland ]]; then
        printf '  %s●%s %-26s native Wayland\n' "$G" "$X" "$app"
        continue
    fi
    cmd="$(tr '\0' ' ' < "/proc/$pid/cmdline" 2>/dev/null)"
    why="no Wayland support, or started without Wayland flags"
    if [[ "$cmd" == *"--ozone-platform=x11"* && "$cmd" == */snap/* ]]; then
        why="Snap package forces --ozone-platform=x11; install the .deb/native package instead"
    elif [[ "$cmd" == *"--ozone-platform=x11"* ]]; then
        why="launched with --ozone-platform=x11; use --ozone-platform=wayland"
    elif [[ "$cmd" == *flatpak* || -n "$(tr '\0' '\n' < "/proc/$pid/environ" 2>/dev/null | grep -m1 '^FLATPAK_ID=')" ]]; then
        why="Flatpak without Wayland access: flatpak override --user --socket=wayland <app-id>"
    elif [[ "$cmd" == *chrome* || "$cmd" == *chromium* || "$cmd" == *electron* || "$cmd" == *brave* ]]; then
        why="old Chromium/Electron: start with --ozone-platform-hint=auto"
    fi
    printf '  %s●%s %-26s %sXWayland%s: %s\n' "$R" "$X" "$app" "$A" "$X" "$why"
done
echo
