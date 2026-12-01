#!/usr/bin/env bash
# Crimson · display menu: scale (HiDPI) and resolution for the focused monitor.
# The choice is applied live and saved to config.d/99-local.conf, so it
# survives reloads and reboots (that file is machine-specific and git-ignored).
#
#   display.sh            rofi menu
#   display.sh scale 1.5  set scale directly (focused monitor)

pkill -x rofi && exit 0

local_conf="${XDG_CONFIG_HOME:-$HOME/.config}/sway/config.d/99-local.conf"

out_json="$(swaymsg -t get_outputs -r)"
name="$(jq -r '.[] | select(.focused) | .name' <<<"$out_json")"
[[ -z "$name" ]] && name="$(jq -r '.[0].name' <<<"$out_json")"
cur_scale="$(jq -r --arg n "$name" '.[] | select(.name == $n) | .scale' <<<"$out_json")"
cur_mode="$(jq -r --arg n "$name" '.[] | select(.name == $n) | .current_mode | "\(.width)x\(.height)@\(.refresh / 1000 | . * 100 | round / 100)Hz"' <<<"$out_json")"

# save <key> <value>: replace this output's "scale"/"mode" line in 99-local.conf
save() {
    mkdir -p "${local_conf%/*}"
    touch "$local_conf"
    grep -vE "^output ${name} $1 " "$local_conf" > "$local_conf.tmp" || true
    printf 'output %s %s %s\n' "$name" "$1" "$2" >> "$local_conf.tmp"
    mv -f "$local_conf.tmp" "$local_conf"
}

apply_scale() {
    swaymsg "output $name scale $1" >/dev/null && save scale "$1"
    notify-send -a crimson -t 2500 -i video-display "Display" "$name · scale $1 (saved)"
}

apply_mode() {
    swaymsg "output $name mode $1" >/dev/null && save mode "$1"
    notify-send -a crimson -t 2500 -i video-display "Display" "$name · $1 (saved)"
}

if [[ "$1" == "scale" && -n "$2" ]]; then apply_scale "$2"; exit; fi

# Menu: common scales first, then every mode the monitor reports
scales=(1 1.25 1.5 1.75 2)
modes="$(jq -r --arg n "$name" '.[] | select(.name == $n) | .modes[]
          | "\(.width)x\(.height)@\(.refresh / 1000 | . * 100 | round / 100)Hz"' <<<"$out_json" \
         | awk '!seen[$0]++' | sort -t x -k1,1nr -k2,2nr)"

menu="$(
    for s in "${scales[@]}"; do
        mark=" "; [[ "$s" == "$cur_scale" || "$s.0" == "$cur_scale" ]] && mark="●"
        printf '%s  scale  %s\n' "$mark" "$s"
    done
    while read -r m; do
        [[ -z "$m" ]] && continue
        mark=" "; [[ "$m" == "$cur_mode" ]] && mark="●"
        printf '%s  mode   %s\n' "$mark" "$m"
    done <<<"$modes"
    command -v wdisplays    >/dev/null && printf '   open   wdisplays (drag & drop layout)\n'
    command -v nwg-displays >/dev/null && printf '   open   nwg-displays\n'
)"

choice="$(printf '%s\n' "$menu" | rofi -dmenu -i -p "display" \
    -mesg "$name · now ${cur_mode} · scale ${cur_scale}   (saved per machine)" \
    -theme ~/.config/rofi/themes/menu.rasi)" || exit 0

read -r kind value _ <<<"${choice#?}"
case "$kind" in
    scale) apply_scale "$value" ;;
    mode)  apply_mode "$value" ;;
    open)  exec "$value" ;;
esac
