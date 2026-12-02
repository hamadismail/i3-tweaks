#!/usr/bin/env bash
# Crimson · display menu: text size, scale (HiDPI) and resolution.
#
#   text 125%   Crisp enlargement: apps draw larger natively (GTK text scale
#               + Xft.dpi for X11 apps), like X11/i3 did. Best on low/medium
#               DPI screens, where a fractional scale looks blurry.
#   scale 1.25  Compositor scaling. Best on high-DPI laptop panels.
#   mode        Resolution / refresh rate.
# Scale and mode are saved to config.d/99-local.conf, text size to gsettings
# and ~/.Xresources, all per machine.
#
#   display.sh             rofi menu
#   display.sh scale 1.5   set scale directly (focused monitor)
#   display.sh text 125    set text size directly (percent)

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

# Text size: GTK text-scaling-factor + Xft.dpi (X11/XWayland apps) — apps lay
# themselves out larger and render on the real pixel grid, so it stays sharp.
apply_text() {
    local pct="${1%\%}" f dpi xres="$HOME/.Xresources"
    [[ "$pct" =~ ^[0-9]+$ ]] || return 1
    f="$(awk -v p="$pct" 'BEGIN{printf "%.2f", p/100}')"
    dpi="$(awk -v p="$pct" 'BEGIN{printf "%d", 96*p/100 + 0.5}')"

    gsettings set org.gnome.desktop.interface text-scaling-factor "$f" 2>/dev/null

    touch "$xres"
    grep -v '^Xft\.dpi:' "$xres" > "$xres.tmp" || true
    printf 'Xft.dpi: %s\n' "$dpi" >> "$xres.tmp"
    mv -f "$xres.tmp" "$xres"
    command -v xrdb >/dev/null && [[ -n "${DISPLAY:-}" ]] && xrdb -merge "$xres"

    local tip="Restart apps to apply."$'\n'"Chrome: Settings → Appearance → Page zoom ${pct}%"$'\n'"VS Code: \"window.zoomLevel\": $(awk -v p="$pct" 'BEGIN{printf "%.1f", log(p/100)/log(1.2)}')"
    if [[ "$cur_scale" != 1 && "$cur_scale" != 1.0 ]]; then
        tip+=$'\n'"Tip: set scale 1 too; text size replaces fractional scaling."
    fi
    notify-send -a crimson -t 9000 -i preferences-desktop-font "Text size ${pct}% (saved)" "$tip"
}

apply_mode() {
    swaymsg "output $name mode $1" >/dev/null && save mode "$1"
    notify-send -a crimson -t 2500 -i video-display "Display" "$name · $1 (saved)"
}

if [[ "$1" == "scale" && -n "$2" ]]; then apply_scale "$2"; exit; fi
if [[ "$1" == "text"  && -n "$2" ]]; then apply_text  "$2"; exit; fi

cur_text="$(gsettings get org.gnome.desktop.interface text-scaling-factor 2>/dev/null)"
cur_text_pct="$(awk -v f="${cur_text:-1}" 'BEGIN{printf "%d", f*100 + 0.5}')"

# Menu: common scales first, then every mode the monitor reports
scales=(1 1.25 1.5 1.75 2)
modes="$(jq -r --arg n "$name" '.[] | select(.name == $n) | .modes[]
          | "\(.width)x\(.height)@\(.refresh / 1000 | . * 100 | round / 100)Hz"' <<<"$out_json" \
         | awk '!seen[$0]++' | sort -t x -k1,1nr -k2,2nr)"

menu="$(
    for t in 100 110 125 150 175; do
        mark=" "; [[ "$t" == "$cur_text_pct" ]] && mark="●"
        printf '%s  text   %s%%%s\n' "$mark" "$t" "$([[ $t == 125 ]] && echo '   ← crisp, like i3')"
    done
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
    -mesg "$name · ${cur_mode} · scale ${cur_scale} · text ${cur_text_pct}%   (saved per machine)" \
    -theme ~/.config/rofi/themes/menu.rasi)" || exit 0

read -r kind value _ <<<"${choice#?}"
case "$kind" in
    text)  apply_text  "$value" ;;
    scale) apply_scale "$value" ;;
    mode)  apply_mode "$value" ;;
    open)  exec "$value" ;;
esac
