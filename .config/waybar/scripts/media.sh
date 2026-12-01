#!/usr/bin/env bash
# Crimson · universal "now playing" for waybar.
# Any MPRIS player (YouTube/Chrome/Firefox, Spotify, VLC, mpv…) and falls
# back to any app playing audio through PipeWire/PulseAudio.
#   media.sh                 JSON for waybar
#   media.sh toggle|next|prev  control the same player the bar shows

# Prefer a "Playing" player; else the first "Paused" one.
pick_player() {
    local p st paused=""
    while read -r p; do
        [[ -z "$p" ]] && continue
        st="$(playerctl -p "$p" status 2>/dev/null)"
        if [[ "$st" == "Playing" ]]; then echo "$p Playing"; return; fi
        [[ "$st" == "Paused" && -z "$paused" ]] && paused="$p"
    done < <(playerctl -l 2>/dev/null)
    [[ -n "$paused" ]] && echo "$paused Paused"
}

read -r player status <<<"$(command -v playerctl >/dev/null && pick_player)"

case "$1" in
    toggle) [[ -n "$player" ]] && exec playerctl -p "$player" play-pause; exit 0 ;;
    next)   [[ -n "$player" ]] && exec playerctl -p "$player" next;       exit 0 ;;
    prev)   [[ -n "$player" ]] && exec playerctl -p "$player" previous;   exit 0 ;;
esac

esc() {  # minimal JSON string escaping (no jq dependency)
    local s="$1"
    s="${s//\\/\\\\}"; s="${s//\"/\\\"}"
    s="${s//$'\n'/\\n}";  s="${s//$'\t'/ }"; s="${s//$'\r'/}"
    printf '%s' "$s"
}
json() {  # json <text> <class> <tooltip>
    printf '{"text":"%s","class":"%s","tooltip":"%s"}\n' "$(esc "$1")" "$(esc "$2")" "$(esc "$3")"
}

if [[ -n "$player" ]]; then
    artist="$(playerctl -p "$player" metadata artist 2>/dev/null)"
    title="$(playerctl -p "$player" metadata title 2>/dev/null)"
    name="${player%%.*}"

    if [[ -n "$artist" && -n "$title" ]]; then info="$artist — $title"
    elif [[ -n "$title" ]];                then info="$title"
    else                                        info="${name^}"
    fi

    if [[ "$status" == "Playing" ]]; then
        json $''"  $info" "playing" "${name^} · playing"$'\n'"$info"$'\n\n'"click: pause · scroll: next/prev"
    else
        json $''"  $info" "paused"  "${name^} · paused"$'\n'"$info"$'\n\n'"click: play · scroll: next/prev"
    fi
    exit 0
fi

# Fallback: any non-corked audio stream (apps without MPRIS)
if command -v pactl >/dev/null 2>&1; then
    app="$(pactl list sink-inputs 2>/dev/null | awk '
        /Corked: no/  { active = 1 }
        /Corked: yes/ { active = 0 }
        active && /application\.name = / {
            sub(/.*application\.name = "/, ""); sub(/"$/, ""); print; exit
        }')"
    if [[ -n "$app" ]]; then
        json $''"  $app" "stream" "$app is playing audio"
        exit 0
    fi
fi

# Nothing playing → empty text hides the module
json "" "stopped" ""
