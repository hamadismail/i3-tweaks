#!/usr/bin/env bash
# Crimson · per-app settings that make apps behave on Sway. Runs at login.
#
#   Zoom: enableWaylandShare=true, so screen sharing goes through the Wayland
#   portal (PipeWire). Without it Zoom tries X11 capture, which on Sway shares
#   a black screen or gets stuck. Zoom rewrites zoomus.conf when it quits, so
#   the file is only edited while Zoom isn't running.

zoom_confs=(
    "$HOME/.var/app/us.zoom.Zoom/config/zoomus.conf"   # Flatpak
    "${XDG_CONFIG_HOME:-$HOME/.config}/zoomus.conf"    # .deb / .rpm
)

if ! pgrep -x zoom >/dev/null 2>&1; then
    for f in "${zoom_confs[@]}"; do
        [[ -f "$f" ]] || continue
        if grep -q '^enableWaylandShare=' "$f"; then
            sed -i 's/^enableWaylandShare=.*/enableWaylandShare=true/' "$f"
        elif grep -q '^\[General\]' "$f"; then
            sed -i '/^\[General\]/a enableWaylandShare=true' "$f"
        else
            printf '[General]\nenableWaylandShare=true\n' >>"$f"
        fi
    done
fi
exit 0
