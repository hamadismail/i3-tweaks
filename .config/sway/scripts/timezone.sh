#!/usr/bin/env bash
# Crimson · timezone switcher (system-wide, via systemd-timedated).
#   timezone.sh                 rofi menu: search all zones, or auto-detect
#   timezone.sh set Asia/Dhaka  set directly
#   timezone.sh auto            detect from your public IP (online lookup)
#
# No sudo needed: timedatectl asks polkit, and the polkit agent started by
# sway shows a password dialog.

pkill -x rofi && exit 0

current="$(timedatectl show -p Timezone --value 2>/dev/null)"
[[ -z "$current" ]] && current="$(readlink -f /etc/localtime | sed 's#.*/zoneinfo/##')"

notify() { notify-send -a crimson -t 4000 -i preferences-system-time "Timezone" "$1"; }

valid_zone() { timedatectl list-timezones | grep -qxF -- "$1"; }

detect_zone() {
    local tz=""
    for url in https://ipapi.co/timezone https://ipinfo.io/timezone; do
        tz="$(curl -fsS --max-time 5 "$url" 2>/dev/null | tr -d '[:space:]')"
        valid_zone "$tz" && { echo "$tz"; return 0; }
    done
    return 1
}

set_zone() {
    local tz="$1"
    if ! valid_zone "$tz"; then notify "Unknown timezone: $tz"; return 1; fi
    if [[ "$tz" == "$current" ]]; then notify "Already set to $tz"; return 0; fi
    local err agent_before
    agent_before="$(agent_pid)"
    if err="$(timedatectl set-timezone "$tz" 2>&1)"; then
        applied "$tz"
    elif [[ "$err" == *"interactive authentication"* ]]; then
        # No polkit agent to show a password dialog: ask in a terminal instead.
        notify "No password dialog available; asking in a terminal"
        set_zone_in_terminal "$tz"
    elif [[ -n "$agent_before" && "$(agent_pid)" != "$agent_before" ]]; then
        # The password dialog crashed mid-request (polkit-gnome does this when
        # there are several admin users) and polkit.sh restarted it.
        notify "The password dialog crashed; asking in a terminal instead"
        set_zone_in_terminal "$tz"
    else
        # "Access denied" with the dialog still alive = cancelled or wrong
        # password. Offer the terminal route anyway.
        local action
        action="$(notify-send -a crimson -t 10000 -i preferences-system-time \
            -A terminal="Use terminal" "Timezone not changed" "${err:-Authentication cancelled}")"
        [[ "$action" == terminal ]] && set_zone_in_terminal "$tz"
        return 1
    fi
}

agent_pid() {
    # Match the process *name* (kernel truncates it to 15 chars), not the full
    # command line, so shells that merely mention the agent don't match.
    pgrep -n 'polkit-(gnome|mate|kde)-au|lxqt-policykit|lxpolkit'
}

set_zone_in_terminal() {
    "$HOME/.config/sway/scripts/term.sh" --float sh -c '
        printf "\033[1;31m:: set timezone → %s\033[0m\n\n" "$1"
        if sudo timedatectl set-timezone "$1"; then exit 0; fi
        printf "\nFailed. Press Enter to close."; read -r _; exit 1' sh "$1"
    # footclient's exit code varies by version, so check the result itself
    [[ "$(timedatectl show -p Timezone --value)" == "$1" ]] && applied "$1"
}

applied() {
    # Waybar caches the zone at startup; restart it so the clock updates.
    pgrep -x waybar >/dev/null && { "$HOME/.config/sway/scripts/waybar.sh" >/dev/null 2>&1 & disown; }
    notify "$current → $1"$'\n'"Now $(TZ="$1" date '+%H:%M  %a %d %b')"
}

case "$1" in
    set)  set_zone "${2:?usage: timezone.sh set Region/City}"; exit ;;
    auto)
        if tz="$(detect_zone)"; then set_zone "$tz"; else notify "Couldn't detect a timezone (offline?)"; fi
        exit ;;
esac

# "● Region/City   UTC+06:00" for every zone. One python process is ~30x
# faster than calling date 485 times; the loop is the fallback.
zone_list() {
    if command -v python3 >/dev/null 2>&1 && timedatectl list-timezones | python3 -c '
import sys, datetime, zoneinfo
cur = sys.argv[1]
now = datetime.datetime.now(datetime.timezone.utc)
for z in sys.stdin.read().split():
    try: off = now.astimezone(zoneinfo.ZoneInfo(z)).strftime("%z")
    except Exception: continue
    print(("●" if z == cur else " "), f"{z:<34} UTC{off[:3]}:{off[3:]}")
' "$current" 2>/dev/null; then
        return
    fi
    timedatectl list-timezones | while read -r z; do
        mark=" "; [[ "$z" == "$current" ]] && mark="●"
        printf '%s %-34s UTC%s\n' "$mark" "$z" "$(TZ="$z" date +%:z)"
    done
}

# Menu: auto-detect first, then every zone with its current UTC offset.
auto_label="  auto-detect from my location (online lookup)"
list="$(
    printf '%s\n' "$auto_label"
    zone_list
)"

choice="$(printf '%s\n' "$list" | rofi -dmenu -i -p "timezone" \
    -mesg "now: $current · $(date '+%H:%M %Z (UTC%:z)')   ·   type a city or region" \
    -theme ~/.config/rofi/themes/menu.rasi)" || exit 0

if [[ "$choice" == "$auto_label" ]]; then
    exec "$0" auto
fi
read -r zone _ <<<"${choice#?}"
[[ -n "$zone" ]] && set_zone "$zone"
