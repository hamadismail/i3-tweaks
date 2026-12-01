#!/usr/bin/env bash
# Crimson · screen recorder (wf-recorder). Run again to stop.
#   record.sh area [audio]   drag a region
#   record.sh full [audio]   focused monitor
#   record.sh status         JSON for the waybar REC indicator
# Recordings go to ~/Videos/Recordings.

runtime="${XDG_RUNTIME_DIR:-/tmp}/crimson-record"
signal=8   # waybar "custom/recorder" listens on SIGRTMIN+8

refresh_bar() { pkill -RTMIN+$signal -x waybar 2>/dev/null; }

if [[ "$1" == "status" ]]; then
    if pgrep -x wf-recorder >/dev/null && [[ -f "$runtime" ]]; then
        start="$(head -n1 "$runtime")"
        file="$(sed -n 2p "$runtime")"
        el=$(( $(date +%s) - start ))
        printf '{"text":"%s REC %02d:%02d","class":"recording","tooltip":"Recording → %s\\nClick to stop"}\n' \
            $'' $((el / 60)) $((el % 60)) "${file##*/}"
    else
        echo '{"text":"","class":"idle"}'
    fi
    exit 0
fi

# Toggle off
if pgrep -x wf-recorder >/dev/null; then
    pkill -INT -x wf-recorder
    file="$(sed -n 2p "$runtime" 2>/dev/null)"
    rm -f "$runtime"
    refresh_bar
    (
        action="$(notify-send -a Recorder -i video-x-generic -t 6000 \
            -A open=Play -A folder="Show in folder" \
            "Recording saved" "${file/#$HOME/\~}")"
        case "$action" in
            open)   xdg-open "$file" ;;
            folder) xdg-open "${file%/*}" ;;
        esac
    ) >/dev/null 2>&1 &
    exit 0
fi

dir="$(xdg-user-dir VIDEOS 2>/dev/null || echo "$HOME/Videos")/Recordings"
mkdir -p "$dir"
file="$dir/rec_$(date +%Y-%m-%d_%H-%M-%S).mp4"

args=(-f "$file")
[[ "$2" == "audio" ]] && args+=(--audio)

case "${1:-area}" in
    area)
        geom="$(slurp -d -w 2 -c '#ff2a4fff' -b '#0b0b0e99' -s '#ff2a4f1a')" || exit 0
        args+=(-g "$geom") ;;
    full)
        args+=(-o "$(swaymsg -t get_outputs | jq -r '.[] | select(.focused) | .name')") ;;
    *)
        echo "usage: record.sh area|full [audio] | status" >&2; exit 1 ;;
esac

printf '%s\n%s\n' "$(date +%s)" "$file" > "$runtime"
notify-send -a Recorder -t 1500 -i media-record "Recording started" "Run the shortcut again to stop"
refresh_bar
wf-recorder "${args[@]}" >/dev/null 2>&1
rm -f "$runtime"
refresh_bar
