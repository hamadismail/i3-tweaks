#!/usr/bin/env bash
# Crimson · night light (blue-light filter) via wlsunset.
#   nightlight.sh toggle | on | off | status
# NIGHTLIGHT_TEMP (Kelvin, default 4000) sets the warmth.

temp="${NIGHTLIGHT_TEMP:-4000}"
signal=9   # waybar "custom/nightlight" listens on SIGRTMIN+9

on()  { pgrep -x wlsunset >/dev/null || { wlsunset -t "$temp" -T "$((temp + 1))" >/dev/null 2>&1 & disown; }; }
off() { pkill -x wlsunset; }

case "${1:-toggle}" in
    toggle) if pgrep -x wlsunset >/dev/null; then off; else on; fi ;;
    on)     on ;;
    off)    off ;;
    status)
        if pgrep -x wlsunset >/dev/null; then
            printf '{"text":"%s","class":"on","tooltip":"Night light on (%sK)\\nClick to turn off"}\n' $'' "$temp"
        else
            printf '{"text":"%s","class":"off","tooltip":"Night light off\\nClick to turn on"}\n' $''
        fi
        exit 0 ;;
    *) echo "usage: nightlight.sh toggle|on|off|status" >&2; exit 1 ;;
esac

sleep 0.2
pkill -RTMIN+$signal -x waybar 2>/dev/null
exit 0
