#!/usr/bin/env bash
# Crimson · wallpaper manager (sway's built-in swaybg).
#   wallpaper.sh restore        last wallpaper (or the default)
#   wallpaper.sh random         random image from ~/Pictures/Wallpapers
#   wallpaper.sh pick           rofi picker with thumbnails
#   wallpaper.sh set <file>     set a specific image
# Also renders a blurred copy for the lock screen when ImageMagick is installed.

dir="${WALLPAPER_DIR:-$HOME/Pictures/Wallpapers}"
state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/crimson"
cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/crimson"
state="$state_dir/wallpaper"
default="$dir/crimson.png"

list_images() {
    find -L "$dir" -maxdepth 2 -type f \
        \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) 2>/dev/null | sort
}

make_lock_image() {
    local src="$1" im=""
    command -v magick  >/dev/null 2>&1 && im="magick"
    [[ -z "$im" ]] && command -v convert >/dev/null 2>&1 && im="convert"
    [[ -z "$im" ]] && return 0
    mkdir -p "$cache_dir"
    # Downscale → blur → upscale is ~20x faster than blurring at full size.
    "$im" "$src" -resize 25% -blur 0x6 -resize 400% \
        -fill '#0b0b0e' -colorize 45% "$cache_dir/lock.png.tmp" 2>/dev/null \
        && mv -f "$cache_dir/lock.png.tmp" "$cache_dir/lock.png"
}

set_wallpaper() {
    local f="$1"
    [[ -f "$f" ]] || { echo "no such file: $f" >&2; return 1; }
    swaymsg "output * bg \"$f\" fill" >/dev/null
    mkdir -p "$state_dir"
    printf '%s\n' "$f" > "$state"
    ( make_lock_image "$f" & ) >/dev/null 2>&1
}

case "${1:-restore}" in
    restore)
        f="$(cat "$state" 2>/dev/null)"
        [[ -f "$f" ]] || f="$default"
        [[ -f "$f" ]] || f="$(list_images | head -n1)"
        [[ -n "$f" ]] && set_wallpaper "$f"
        ;;
    random)
        current="$(cat "$state" 2>/dev/null)"
        f="$(list_images | grep -vxF -- "$current" | shuf -n1)"
        [[ -n "$f" ]] && set_wallpaper "$f"
        ;;
    pick)
        pkill -x rofi && exit 0
        choice="$(list_images | while read -r img; do
                      printf '%s\0icon\x1f%s\n' "${img#"$dir"/}" "$img"
                  done | rofi -dmenu -i -p "wallpaper" -show-icons \
                      -theme ~/.config/rofi/themes/menu.rasi \
                      -theme-str 'element-icon { size: 3.2em; } listview { lines: 6; }')" || exit 0
        [[ -n "$choice" ]] && set_wallpaper "$dir/$choice"
        ;;
    set)
        set_wallpaper "${2:?usage: wallpaper.sh set <file>}"
        ;;
    *)
        echo "usage: wallpaper.sh restore|random|pick|set <file>" >&2; exit 1
        ;;
esac
