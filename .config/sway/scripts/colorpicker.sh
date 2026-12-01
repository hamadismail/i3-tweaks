#!/usr/bin/env bash
# Crimson · pick a color anywhere on screen → hex code in the clipboard.
# Uses hyprpicker if installed, else slurp + grim + ImageMagick.

if command -v hyprpicker >/dev/null 2>&1; then
    color="$(hyprpicker --format=hex --no-fancy 2>/dev/null)"
else
    pos="$(slurp -p -b '#00000000' -c '#ff2a4fff')" || exit 0
    im=magick; command -v magick >/dev/null 2>&1 || im=convert
    color="#$(grim -g "$pos" -t ppm - | "$im" - -format '%[hex:p{0,0}]' info:- | cut -c1-6)"
fi

[[ "$color" =~ ^#[0-9A-Fa-f]{6} ]] || exit 0
color="${color:0:7}"
printf '%s' "$color" | wl-copy

# Swatch icon for the notification
swatch="${XDG_RUNTIME_DIR:-/tmp}/crimson-swatch.png"
icon="color-select"
if command -v magick >/dev/null 2>&1; then
    magick -size 64x64 "xc:$color" "$swatch" && icon="$swatch"
elif command -v convert >/dev/null 2>&1; then
    convert -size 64x64 "xc:$color" "$swatch" && icon="$swatch"
fi
notify-send -a "Color picker" -i "$icon" "$color" "Copied to clipboard"
