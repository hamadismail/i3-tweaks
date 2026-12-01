#!/usr/bin/env bash
# Crimson · screenshots (grim + slurp + wl-copy, swappy for annotation).
#   screenshot.sh full     focused monitor
#   screenshot.sh all      every monitor
#   screenshot.sh area     drag a region
#   screenshot.sh window   focused window
#   screenshot.sh edit     drag a region, open in swappy
# Every capture is saved to ~/Pictures/Screenshots AND copied to the clipboard.

mode="${1:-area}"
dir="$(xdg-user-dir PICTURES 2>/dev/null || echo "$HOME/Pictures")/Screenshots"
mkdir -p "$dir"
file="$dir/shot_$(date +%Y-%m-%d_%H-%M-%S)_${mode}.png"

slurp_area() {
    slurp -d -w 2 -c '#ff2a4fff' -b '#0b0b0e99' -s '#ff2a4f1a' -B '#ff2a4f22' -F 'Iosevka Nerd Font'
}

case "$mode" in
    full)
        out="$(swaymsg -t get_outputs | jq -r '.[] | select(.focused) | .name')"
        grim -o "$out" "$file" ;;
    all)
        grim "$file" ;;
    area)
        geom="$(slurp_area)" || exit 0
        grim -g "$geom" "$file" ;;
    window)
        geom="$(swaymsg -t get_tree | jq -r '.. | objects | select(.focused? == true) | .rect | "\(.x),\(.y) \(.width)x\(.height)"' | head -n1)"
        grim -g "$geom" "$file" ;;
    edit)
        geom="$(slurp_area)" || exit 0
        grim -g "$geom" - | swappy -f - -o "$file"
        exit 0 ;;
    *)
        echo "usage: screenshot.sh full|all|area|window|edit" >&2; exit 1 ;;
esac

[[ -s "$file" ]] || { notify-send -a Screenshot -u critical "Screenshot failed"; exit 1; }
wl-copy --type image/png < "$file"

# Notification with actions (runs in background so the keybind returns at once)
(
    action="$(notify-send -a Screenshot -i "$file" -t 6000 \
        -A open=Open -A edit=Annotate -A folder="Show in folder" \
        "Screenshot captured" "${file/#$HOME/\~}"$'\n'"Copied to clipboard")"
    case "$action" in
        open)   xdg-open "$file" ;;
        edit)   swappy -f "$file" ;;
        folder) xdg-open "$dir" ;;
    esac
) >/dev/null 2>&1 &
