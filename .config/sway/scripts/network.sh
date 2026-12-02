#!/usr/bin/env bash
# Crimson · network menu (NetworkManager + rofi), like GNOME's quick settings.
#   network.sh          Wi-Fi networks, wired connections, saved networks
#   network.sh saved    saved Wi-Fi networks (connect / forget)
#
# Pick a network to connect: saved ones connect at once, new secured ones ask
# for the password. Pick the connected one to disconnect or forget it.
# Opened from the notification panel, waybar (right-click network) and the
# settings hub.

pkill -x rofi && exit 0
command -v nmcli >/dev/null 2>&1 || { notify-send -a crimson -u critical "Network" "NetworkManager (nmcli) is not installed"; exit 1; }

theme="$HOME/.config/rofi/themes/menu.rasi"
red='#ff2a4f' dim='#5c4f55' sub='#8b7d83' green='#7bd88f'

note() { notify-send -a crimson -i network-wireless -t 3000 "$@"; }
esc()  { local s="${1//&/&amp;}"; s="${s//</&lt;}"; printf '%s' "${s//>/&gt;}"; }

pick() {  # pick <prompt> <message>  (rows on stdin: "id<TAB>markup")
    rofi -dmenu -i -markup-rows -p "$1" -mesg "$2" \
        -display-columns 2 -display-column-separator $'\t' \
        -theme "$theme" -theme-str 'window { width: 600px; } listview { lines: 14; }'
}

ask() {  # ask <prompt> <message> [password]
    local extra=(); [[ "${3:-}" == password ]] && extra=(-password)
    rofi -dmenu -p "$1" -mesg "$2" "${extra[@]}" -theme "$theme" \
        -theme-str 'window { width: 600px; } listview { lines: 0; }' </dev/null
}

bars() {  # signal % → ▂▄▆█ with the missing bars dimmed
    local n=$(( $1 >= 75 ? 4 : $1 >= 50 ? 3 : $1 >= 25 ? 2 : 1 ))
    printf "<span color='%s'>%s</span><span color='%s'>%s</span>" \
        "$red" "${BARS:0:n}" "$dim" "${BARS:n}"
}
BARS="▂▄▆█"

wifi_on() { [[ "$(nmcli radio wifi)" == enabled ]]; }
saved_wifi() { nmcli -t -f NAME,TYPE connection show | awk -F: '$2 == "802-11-wireless" { sub(/:802-11-wireless$/, ""); print }'; }

# ─── actions ─────────────────────────────────────────────────────────────────
connect_wifi() {  # connect_wifi <ssid> <security>
    local ssid="$1" sec="$2" pw out
    if nmcli -t -f NAME connection show | grep -Fxq -- "$ssid"; then
        note "Wi-Fi" "Connecting to $ssid…"
        out="$(nmcli connection up id "$ssid" 2>&1)" && { note "Wi-Fi" "Connected to $ssid"; return; }
        # saved password no longer works: ask again
        [[ -z "$sec" ]] && { note -u critical "Wi-Fi" "Could not connect to $ssid"; return; }
        pw="$(ask "password" "$ssid · the saved password didn't work" password)" || return
        nmcli connection modify id "$ssid" wifi-sec.psk "$pw" &&
            nmcli connection up id "$ssid" >/dev/null 2>&1 &&
            note "Wi-Fi" "Connected to $ssid" || note -u critical "Wi-Fi" "Could not connect to $ssid"
        return
    fi

    if [[ -n "$sec" ]]; then
        pw="$(ask "password" "$ssid · $sec" password)" || return
        [[ -z "$pw" ]] && return
        note "Wi-Fi" "Connecting to $ssid…"
        out="$(nmcli device wifi connect "$ssid" password "$pw" 2>&1)"
    else
        note "Wi-Fi" "Connecting to $ssid (open network)…"
        out="$(nmcli device wifi connect "$ssid" 2>&1)"
    fi
    if [[ $? -eq 0 ]]; then
        note "Wi-Fi" "Connected to $ssid"
    else
        # don't keep a profile with a wrong password around
        nmcli connection delete id "$ssid" >/dev/null 2>&1
        note -u critical "Wi-Fi" "Could not connect to $ssid"$'\n'"${out##*Error: }"
    fi
}

active_wifi_menu() {  # active_wifi_menu <ssid>
    local ssid="$1" c
    c="$(printf '%s\t%s\n' \
        disc  "   Disconnect" \
        forget "   Forget this network" \
        edit  "   Edit connection (advanced)" \
        back  "   Back" | pick "$ssid" "Connected · $(nmcli -g IP4.ADDRESS device show "$wifi_dev" 2>/dev/null | head -n1)")" || return
    case "${c%%$'\t'*}" in
        disc)   nmcli device disconnect "$wifi_dev" >/dev/null && note "Wi-Fi" "Disconnected from $ssid" ;;
        forget) nmcli connection delete id "$ssid" >/dev/null && note "Wi-Fi" "Forgot $ssid" ;;
        edit)   exec nm-connection-editor ;;
        back)   exec "$0" ;;
    esac
}

wired_menu() {  # wired_menu <device> <state> <connection>
    local dev="$1" state="$2" con="$3" rows c
    rows="$(
        if [[ "$state" == connected ]]; then
            printf 'down\t   Disconnect %s\n' "$(esc "$dev")"
        elif [[ "$state" != unavailable ]]; then
            printf 'up\t   Connect %s\n' "$(esc "$dev")"
        fi
        # wired profiles: switch between them (e.g. DHCP vs static IP)
        nmcli -t -f NAME,TYPE connection show | awk -F: '$NF == "802-3-ethernet" { NF--; print }' OFS=: |
        while IFS= read -r p; do
            mark=" "; [[ "$p" == "$con" ]] && mark="<span color='$green'></span>"
            printf 'prof:%s\t%s  Use profile  %s\n' "$p" "$mark" "$(esc "$p")"
        done
        printf 'new\t   New wired profile (advanced)\n'
        printf 'edit\t   Edit wired connections (advanced)\n'
        printf 'back\t   Back\n'
    )"
    local msg="$dev · $state"; [[ "$state" == unavailable ]] && msg="$dev · cable unplugged"
    c="$(printf '%s\n' "$rows" | pick "wired" "$msg")" || return
    case "${c%%$'\t'*}" in
        up)     nmcli device connect "$dev" >/dev/null 2>&1 && note "Wired" "$dev connected" || note -u critical "Wired" "Could not connect $dev" ;;
        down)   nmcli device disconnect "$dev" >/dev/null && note "Wired" "$dev disconnected" ;;
        prof:*) p="${c%%$'\t'*}"; p="${p#prof:}"
                nmcli connection up id "$p" ifname "$dev" >/dev/null 2>&1 && note "Wired" "Using $p" || note -u critical "Wired" "Could not activate $p" ;;
        new)    exec nm-connection-editor --create --type=802-3-ethernet ;;
        edit)   exec nm-connection-editor ;;
        back)   exec "$0" ;;
    esac
}

saved_menu() {
    local c n
    c="$(
        saved_wifi | while IFS= read -r n; do printf 'net:%s\t   %s\n' "$n" "$(esc "$n")"; done
        printf 'back\t   Back\n'
    )"
    c="$(printf '%s\n' "$c" | pick "saved" "Saved Wi-Fi networks · pick one to connect or forget")" || return
    [[ "${c%%$'\t'*}" == back ]] && exec "$0"
    n="${c%%$'\t'*}"; n="${n#net:}"
    c="$(printf '%s\t%s\n' up "   Connect" forget "   Forget" | pick "$n" "Saved network")" || return
    case "${c%%$'\t'*}" in
        up)     nmcli connection up id "$n" >/dev/null 2>&1 && note "Wi-Fi" "Connected to $n" || note -u critical "Wi-Fi" "$n is not in range" ;;
        forget) nmcli connection delete id "$n" >/dev/null && note "Wi-Fi" "Forgot $n" ;;
    esac
}

wifi_dev="$(nmcli -t -f DEVICE,TYPE device | awk -F: '$2 == "wifi" { print $1; exit }')"

[[ "${1:-}" == saved ]] && { saved_menu; exit; }

# ─── main menu ───────────────────────────────────────────────────────────────
# Show the last scan at once and refresh it in the background for next time.
# If the cached scan is (nearly) empty, scan now instead: it takes ~3 s.
scan=""
if [[ -n "$wifi_dev" ]] && wifi_on; then
    scan="$(nmcli -t -e no -f ACTIVE,SIGNAL,SECURITY,SSID device wifi list --rescan no 2>/dev/null)"
    if (( $(grep -c . <<<"$scan") <= 1 )); then
        note "Wi-Fi" "Scanning…"
        scan="$(nmcli -t -e no -f ACTIVE,SIGNAL,SECURITY,SSID device wifi list --rescan yes 2>/dev/null)"
    else
        nmcli device wifi rescan >/dev/null 2>&1 &
    fi
fi

rows="$(
    if [[ -n "$wifi_dev" ]]; then
        printf 'noop\t<span color="%s">── wi-fi</span>\n' "$dim"
        if wifi_on; then
            printf 'radio\t   Wi-Fi   <span color="%s">on · turn off</span>\n' "$green"
            # ACTIVE:SIGNAL:SECURITY:SSID — SSID last, so ":" inside it is safe
            printf '%s\n' "$scan" |
            awk -F: '{ ssid = $0; sub(/^[^:]*:[^:]*:[^:]*:/, "", ssid)
                       if (ssid == "") next
                       if (!(ssid in best) || $1 == "yes" || ($2 > sig[ssid] && act[ssid] != "yes")) {
                           best[ssid] = 1; act[ssid] = $1; sig[ssid] = $2; sec[ssid] = $3 }
                     }
                     END { for (s in best) printf "%s\t%03d\t%s\t%s\n", (act[s] == "yes" ? 0 : 1), sig[s], sec[s], s }' |
            sort -t$'\t' -k1,1n -k2,2nr |
            while IFS=$'\t' read -r inactive sig sec ssid; do
                sig=$((10#$sig)); lock="  "
                [[ -n "$sec" && "$sec" != "--" ]] && lock="<span color='$sub'></span> " || sec=""
                if [[ "$inactive" == 0 ]]; then
                    printf 'active\t%s  <b><span color="%s">%s</span></b>  %s<span color="%s">connected</span>\n' \
                        "$(bars "$sig")" "$red" "$(esc "$ssid")" "$lock" "$green"
                else
                    # id carries security + SSID base64-encoded (SSIDs may hold ":" or spaces)
                    printf 'wifi:%s:%s\t%s  %s  %s<span color="%s">%s</span>\n' \
                        "$(printf '%s' "$sec" | base64 -w0)" "$(printf '%s' "$ssid" | base64 -w0)" \
                        "$(bars "$sig")" "$(esc "$ssid")" "$lock" "$dim" "$sec"
                fi
            done
            printf 'rescan\t   Scan again\n'
            printf 'hidden\t   Connect to a hidden network\n'
        else
            printf 'radio\t   Wi-Fi   <span color="%s">off · turn on</span>\n' "$dim"
        fi
    fi

    eth="$(nmcli -t -f DEVICE,TYPE,STATE,CONNECTION device | awk -F: '$2 == "ethernet"')"
    if [[ -n "$eth" ]]; then
        printf 'noop\t<span color="%s">── wired</span>\n' "$dim"
        while IFS=: read -r dev _ state con; do
            case "$state" in
                connected)   st="<span color='$green'>connected</span> · $(esc "$con")" ;;
                unavailable) st="<span color='$dim'>cable unplugged</span>" ;;
                *)           st="<span color='$sub'>$state</span>" ;;
            esac
            printf 'eth:%s:%s:%s\t   %s   %s\n' "$dev" "$state" "$con" "$(esc "$dev")" "$st"
        done <<<"$eth"
    fi

    printf 'noop\t<span color="%s">── more</span>\n' "$dim"
    [[ -n "$wifi_dev" ]] && printf 'saved\t   Saved Wi-Fi networks\n'
    command -v nm-connection-editor >/dev/null && printf 'editor\t   Network connections (advanced)\n'
    printf 'tui\t   nmtui (terminal)\n'
)"

status="$(nmcli -t -f TYPE,STATE,CONNECTION device | awk -F: '$2 == "connected" && $1 != "loopback" { printf "%s%s", sep, $3; sep = " · " }')"
choice="$(printf '%s\n' "$rows" | pick "network" "${status:-not connected}")" || exit 0
id="${choice%%$'\t'*}"

case "$id" in
    noop)    exec "$0" ;;
    radio)   if wifi_on; then nmcli radio wifi off; note "Wi-Fi" "Turned off"
             else nmcli radio wifi on; note "Wi-Fi" "Turned on · scanning…"; sleep 3; exec "$0"; fi ;;
    active)  active_wifi_menu "$(nmcli -t -e no -f ACTIVE,SSID device wifi list --rescan no | awk -F: '$1 == "yes" { sub(/^yes:/, ""); print; exit }')" ;;
    wifi:*)  IFS=: read -r _ sec64 ssid64 <<<"$id"
             connect_wifi "$(base64 -d <<<"$ssid64")" "$(base64 -d <<<"$sec64")" ;;
    rescan)  note "Wi-Fi" "Scanning…"; nmcli device wifi list --rescan yes >/dev/null 2>&1; exec "$0" ;;
    hidden)  ssid="$(ask "ssid" "Name of the hidden network")" || exit 0
             [[ -z "$ssid" ]] && exit 0
             pw="$(ask "password" "$ssid · leave empty for an open network" password)" || exit 0
             if [[ -n "$pw" ]]; then out="$(nmcli device wifi connect "$ssid" password "$pw" hidden yes 2>&1)"
             else out="$(nmcli device wifi connect "$ssid" hidden yes 2>&1)"; fi
             [[ $? -eq 0 ]] && note "Wi-Fi" "Connected to $ssid" || { nmcli connection delete id "$ssid" >/dev/null 2>&1; note -u critical "Wi-Fi" "Could not connect to $ssid"; } ;;
    eth:*)   IFS=: read -r _ dev state con <<<"$id"; wired_menu "$dev" "$state" "$con" ;;
    saved)   saved_menu ;;
    editor)  exec nm-connection-editor ;;
    tui)     exec "$HOME/.config/sway/scripts/term.sh" --float nmtui ;;
esac
