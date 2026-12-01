#!/usr/bin/env bash
# Crimson · power menu (lock / suspend / logout / reboot / shutdown).

pkill -x rofi && exit 0

theme=~/.config/rofi/themes/powermenu.rasi
confirm_theme=~/.config/rofi/themes/confirm.rasi

lock=$''
suspend=$''
logout=$''
reboot=$''
shutdown=$''
yes=$''
no=$''

host="$(cat /proc/sys/kernel/hostname 2>/dev/null || uname -n)"
up="$(uptime -p 2>/dev/null | sed 's/^up //')"

confirm() {
    local ans
    ans="$(printf '%s\n%s\n' "$yes" "$no" | rofi -dmenu -p "$1?" -mesg "Really $1?" -theme "$confirm_theme")"
    [[ "$ans" == "$yes" ]]
}

# Direct action (waybar power drawer): powermenu.sh lock|suspend|logout|reboot|shutdown
case "${1:-}" in
    lock)     choice="$lock" ;;
    suspend)  choice="$suspend" ;;
    logout)   choice="$logout" ;;
    reboot)   choice="$reboot" ;;
    shutdown) choice="$shutdown" ;;
    "")       choice="$(printf '%s\n' "$lock" "$suspend" "$logout" "$reboot" "$shutdown" \
                  | rofi -dmenu -p "${USER}@${host}" -mesg "uptime :: ${up:-?}" -theme "$theme")" || exit 0 ;;
    *)        echo "usage: powermenu.sh [lock|suspend|logout|reboot|shutdown]" >&2; exit 1 ;;
esac

case "$choice" in
    "$lock")     ~/.config/sway/scripts/lock.sh ;;
    "$suspend")  playerctl -a pause 2>/dev/null; systemctl suspend ;;
    "$logout")   confirm "log out"  && swaymsg exit ;;
    "$reboot")   confirm "reboot"   && systemctl reboot ;;
    "$shutdown") confirm "shut down" && systemctl poweroff ;;
esac
