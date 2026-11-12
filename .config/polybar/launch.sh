#!/usr/bin/env bash

# Polybar Launch Script
# Author: Hamad Ismail (@hamadismail)

DIR="$HOME/.config/polybar"

# Terminate already running bar instances
polybar-msg cmd quit >/dev/null 2>&1 || killall -q polybar

# Wait until the processes have been shut down
while pgrep -u "$UID" -x polybar >/dev/null; do sleep 0.2; done

# Launch top and bottom bars
polybar top -c "$DIR/config.ini" >/tmp/polybar-top.log 2>&1 &
disown
polybar bottom -c "$DIR/config.ini" >/tmp/polybar-bottom.log 2>&1 &
disown
