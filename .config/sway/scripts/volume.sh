#!/usr/bin/env bash
# Crimson · volume control with OSD.
#   volume.sh up|down|mute|mic
# Uses SwayOSD when its server is running, otherwise wpctl/pactl and a
# notification with a progress bar (rendered by swaync).

step=5
max=150   # allow boosting past 100%

if command -v swayosd-client >/dev/null 2>&1 && pgrep -x swayosd-server >/dev/null; then
    case "$1" in
        up)   exec swayosd-client --output-volume "+$step" --max-volume "$max" ;;
        down) exec swayosd-client --output-volume "-$step" ;;
        mute) exec swayosd-client --output-volume mute-toggle ;;
        mic)  exec swayosd-client --input-volume mute-toggle ;;
    esac
fi

notify() {  # notify <summary> <percent> <icon>
    notify-send -a crimson-osd -t 1200 -i "$3" \
        -h string:x-canonical-private-synchronous:volume \
        -h "int:value:$2" "$1"
}

if command -v wpctl >/dev/null 2>&1; then
    case "$1" in
        up)   wpctl set-mute @DEFAULT_AUDIO_SINK@ 0
              wpctl set-volume -l "$(awk "BEGIN{print $max/100}")" @DEFAULT_AUDIO_SINK@ "${step}%+" ;;
        down) wpctl set-volume @DEFAULT_AUDIO_SINK@ "${step}%-" ;;
        mute) wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
        mic)  wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
              if wpctl get-volume @DEFAULT_AUDIO_SOURCE@ | grep -q MUTED; then
                  notify "Microphone muted" 0 microphone-sensitivity-muted-symbolic
              else
                  notify "Microphone live" 100 audio-input-microphone-symbolic
              fi
              exit 0 ;;
        *)    echo "usage: volume.sh up|down|mute|mic" >&2; exit 1 ;;
    esac
    out="$(wpctl get-volume @DEFAULT_AUDIO_SINK@)"          # "Volume: 0.45 [MUTED]"
    vol="$(awk '{printf "%d", $2 * 100 + 0.5}' <<<"$out")"
    muted=0; [[ "$out" == *MUTED* ]] && muted=1
else
    case "$1" in
        up)   pactl set-sink-mute @DEFAULT_SINK@ 0; pactl set-sink-volume @DEFAULT_SINK@ "+${step}%" ;;
        down) pactl set-sink-volume @DEFAULT_SINK@ "-${step}%" ;;
        mute) pactl set-sink-mute @DEFAULT_SINK@ toggle ;;
        mic)  pactl set-source-mute @DEFAULT_SOURCE@ toggle; exit 0 ;;
    esac
    vol="$(pactl get-sink-volume @DEFAULT_SINK@ | grep -oE '[0-9]+%' | head -n1 | tr -d %)"
    muted=0; pactl get-sink-mute @DEFAULT_SINK@ | grep -q yes && muted=1
fi

if (( muted )); then
    notify "Muted" 0 audio-volume-muted-symbolic
elif (( vol < 34 )); then
    notify "Volume ${vol}%" "$vol" audio-volume-low-symbolic
elif (( vol < 67 )); then
    notify "Volume ${vol}%" "$vol" audio-volume-medium-symbolic
else
    notify "Volume ${vol}%" "$vol" audio-volume-high-symbolic
fi
