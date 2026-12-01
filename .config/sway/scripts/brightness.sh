#!/usr/bin/env bash
# Crimson · screen brightness with OSD.   brightness.sh up|down

step=5

if command -v swayosd-client >/dev/null 2>&1 && pgrep -x swayosd-server >/dev/null; then
    case "$1" in
        up)   exec swayosd-client --brightness "+$step" ;;
        down) exec swayosd-client --brightness "-$step" ;;
    esac
fi

case "$1" in
    up)   brightnessctl -q set "${step}%+" ;;
    down) brightnessctl -q -n2 set "${step}%-" ;;   # -n2: never go fully black
    *)    echo "usage: brightness.sh up|down" >&2; exit 1 ;;
esac

pct="$(brightnessctl -m | awk -F, '{gsub("%","",$4); print $4}')"
notify-send -a crimson-osd -t 1200 -i display-brightness-symbolic \
    -h string:x-canonical-private-synchronous:brightness \
    -h "int:value:$pct" "Brightness ${pct}%"
