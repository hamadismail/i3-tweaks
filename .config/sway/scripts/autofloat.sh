#!/usr/bin/env bash
# Crimson · float dialogs that don't say they're dialogs.
#
# Sway floats a Wayland window only when it names a parent or has a fixed
# size, and an XWayland one only when it's typed as a dialog. Lots of apps
# (Electron, Qt, Zoom, Chrome sign-in popups, zenity…) do neither, so their
# confirmations and prompts open as tiles. This watcher floats and centres
# every new window that asks for a small size (sway's "geometry" field is
# the size the app requested, before tiling).
#
#   AUTOFLOAT_MAX="960x720"   largest size treated as a dialog
#   AUTOFLOAT_SKIP=regex      app_id / class never auto-floated (case-insensitive)
#
# Tile a window back with Super+Shift+Space. Started by 30-autostart.conf;
# a new start replaces the old one.

max="${AUTOFLOAT_MAX:-960x720}"
max_w="${max%x*}" max_h="${max#*x}"
# terminals open small but are main windows; zoom is handled by 60-rules.conf
skip="${AUTOFLOAT_SKIP:-^(foot|footclient|alacritty|kitty|org\.wezfurlong\.wezterm|com\.mitchellh\.ghostty|xterm|floating_term|dropdown_term|zoom|us\.zoom\.zoom)$}"

pidfile="${XDG_RUNTIME_DIR:-/tmp}/crimson-autofloat.pid"
if [[ -f "$pidfile" ]]; then
    old="$(cat "$pidfile")"
    # started with setsid: kill the old watcher's whole group (swaymsg + jq too)
    [[ -n "$old" && "$old" != "$$" ]] && { kill -- "-$old" 2>/dev/null || kill "$old" 2>/dev/null; }
fi
echo $$ >"$pidfile"

swaymsg -t subscribe -m '["window"]' |
jq --unbuffered -r --argjson w "$max_w" --argjson h "$max_h" --arg skip "$skip" '
    select(.change == "new") | .container
    | select(.type == "con")                                   # not floated by a rule already
    | select(.geometry.width  > 50 and .geometry.height > 50)  # skip 1×1 helper windows
    | select(.geometry.width <= $w and .geometry.height <= $h)
    | select(((.app_id // .window_properties.class // "") | test($skip; "i")) | not)
    | .id' |
while read -r id; do
    swaymsg "[con_id=$id] floating enable, move position center" >/dev/null 2>&1
done
