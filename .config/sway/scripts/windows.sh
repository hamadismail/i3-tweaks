#!/usr/bin/env bash
# Crimson · window switcher across all workspaces (swaymsg + jq + rofi).

pkill -x rofi && exit 0

list="$(swaymsg -t get_tree | jq -r '
  .nodes[] | select(.type == "output") | .nodes[] | select(.type == "workspace")
  | (if .name == "__i3_scratch" then "S" else .name end) as $ws
  | recurse(.nodes[]?, .floating_nodes[]?)
  | select(.pid? and (.type == "con" or .type == "floating_con"))
  | [(.id | tostring), $ws, (.app_id // .window_properties.class // "?"), (.name // "")]
  | @tsv' | awk -F'\t' '{ printf "%s\t[%2s]  %-18.18s  %s\n", $1, $2, $3, $4 }')"

[[ -z "$list" ]] && exit 0

choice="$(printf '%s\n' "$list" | rofi -dmenu -i -p "windows" \
    -display-columns 2 -display-column-separator $'\t' \
    -theme ~/.config/rofi/themes/menu.rasi)" || exit 0

id="${choice%%$'\t'*}"
[[ "$id" =~ ^[0-9]+$ ]] && swaymsg "[con_id=$id] focus" >/dev/null
