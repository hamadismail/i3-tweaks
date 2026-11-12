#!/usr/bin/env bash
# ┌────────────────────────────────────────────────────────────────────────────┐
# │  Universal Media Status & Control Script for Polybar                       │
# │  Supports any browser (YouTube/Chrome/Firefox), VLC, Spotify, mpv & audio  │
# │  Author  : Hamad Ismail (@hamadismail)                                     │
# │  Mail    : hamad.ismail.gub@gmail.com                                      │
# └────────────────────────────────────────────────────────────────────────────┘

MAX_LEN=35

truncate_text() {
    local text="$1"
    if [[ ${#text} -gt $MAX_LEN ]]; then
        echo "${text:0:$MAX_LEN}..."
    else
        echo "$text"
    fi
}

# 1. Check MPRIS players via playerctl (Browsers, VLC, Spotify, mpv, etc.)
if command -v playerctl >/dev/null 2>&1; then
    # Prefer a currently 'Playing' player if multiple exist; otherwise pick the first available
    ACTIVE_PLAYER=""
    for p in $(playerctl -l 2>/dev/null); do
        st=$(playerctl -p "$p" status 2>/dev/null)
        if [[ "$st" == "Playing" ]]; then
            ACTIVE_PLAYER="$p"
            STATUS="Playing"
            break
        elif [[ "$st" == "Paused" && -z "$ACTIVE_PLAYER" ]]; then
            ACTIVE_PLAYER="$p"
            STATUS="Paused"
        fi
    done

    if [[ -n "${ACTIVE_PLAYER:-}" ]]; then
        ARTIST=$(playerctl -p "$ACTIVE_PLAYER" metadata artist 2>/dev/null)
        TITLE=$(playerctl -p "$ACTIVE_PLAYER" metadata title 2>/dev/null)
        PLAYER_NAME="${ACTIVE_PLAYER%%.*}"

        if [[ -n "$ARTIST" && -n "$TITLE" ]]; then
            INFO="$ARTIST - $TITLE"
        elif [[ -n "$TITLE" ]]; then
            INFO="$TITLE"
        else
            INFO="${PLAYER_NAME^}"
        fi

        # Sanitize any '%' characters for Polybar
        INFO="${INFO//%/%%}"
        DISPLAY_TEXT=$(truncate_text "$INFO")

        if [[ "$STATUS" == "Playing" ]]; then
            TOGGLE_ICON=""
        else
            TOGGLE_ICON=""
        fi

        # Output with clickable Prev / Play-Pause / Next buttons
        echo " %{A1:playerctl -p $ACTIVE_PLAYER previous:}%{A} %{A1:playerctl -p $ACTIVE_PLAYER play-pause:}$TOGGLE_ICON  $DISPLAY_TEXT%{A} %{A1:playerctl -p $ACTIVE_PLAYER next:}%{A}"
        exit 0
    fi
fi

# 2. Fallback: Check active PulseAudio / PipeWire audio streams (non-MPRIS apps)
if command -v pactl >/dev/null 2>&1; then
    ACTIVE_APP=$(pactl list sink-inputs 2>/dev/null | awk '
        /Corked: no/ { active=1 }
        /Corked: yes/ { active=0 }
        active && /application\.name = / {
            gsub(/.*application\.name = "|"/, "");
            print $0;
            exit
        }
    ')
    if [[ -n "$ACTIVE_APP" ]]; then
        DISPLAY_TEXT=$(truncate_text "$ACTIVE_APP")
        echo "  Playing: $DISPLAY_TEXT"
        exit 0
    fi
fi

# 3. Default when no audio/video is playing
echo " No Media"
