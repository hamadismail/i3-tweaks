#!/usr/bin/env bash
# Crimson · screen brightness with OSD.   brightness.sh up|down
#
# Laptops often expose several backlight devices, and brightnessctl picks the
# first alphabetically, which is often a dead "acpi_video0". This picks the
# real panel instead (raw → platform → firmware, like the kernel's own
# preference). Override with BACKLIGHT_DEVICE=name in ~/.config/sway/env.

step=5

pick_device() {
    [[ -n "${BACKLIGHT_DEVICE:-}" ]] && { echo "$BACKLIGHT_DEVICE"; return; }
    local d t best="" best_rank=9 rank
    for d in /sys/class/backlight/*; do
        [[ -e "$d" ]] || continue
        t="$(cat "$d/type" 2>/dev/null)"
        case "$t" in raw) rank=0 ;; platform) rank=1 ;; firmware) rank=2 ;; *) rank=3 ;; esac
        (( rank < best_rank )) && { best="${d##*/}"; best_rank=$rank; }
    done
    echo "$best"
}

dev="$(pick_device)"
if [[ -z "$dev" ]]; then
    notify-send -a crimson -u low "Brightness" "No backlight device (external monitors need ddcutil)"
    exit 1
fi

case "$1" in
    up)   arg="${step}%+" ;;
    down) arg="${step}%-" ;;
    *)    echo "usage: brightness.sh up|down" >&2; exit 1 ;;
esac

# -n2: never go fully black on "down"
if ! err="$(brightnessctl -q -d "$dev" -n2 set "$arg" 2>&1)"; then
    notify-send -a crimson -u critical "Brightness: permission denied" \
        "Add yourself to the video group, then log out and back in:"$'\n'"sudo usermod -aG video $USER"$'\n\n'"$err"
    exit 1
fi

pct="$(brightnessctl -d "$dev" -m | awk -F, '{gsub("%","",$4); print $4}')"

# OSD: SwayOSD's progress pop-up if it runs, else a swaync notification bar
if command -v swayosd-client >/dev/null 2>&1 && pgrep -x swayosd-server >/dev/null; then
    swayosd-client --custom-icon display-brightness-symbolic \
        --custom-progress "$(awk -v p="$pct" 'BEGIN{printf "%.2f", p/100}')" >/dev/null 2>&1 && exit 0
fi
notify-send -a crimson-osd -t 1200 -i display-brightness-symbolic \
    -h string:x-canonical-private-synchronous:brightness \
    -h "int:value:$pct" "Brightness ${pct}%"
