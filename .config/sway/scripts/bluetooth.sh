#!/usr/bin/env bash
# Crimson · Bluetooth menu (bluetoothctl + rofi), like GNOME's quick settings.
#   bluetooth.sh        power, paired devices, pair a new device
#
# Pick a device to connect / disconnect / forget it. "Pair a new device"
# scans for 10 s and lists what it finds. PIN / passkey confirmations are
# shown by blueman-applet's agent, which runs in the background.
# Opened from the notification panel and the settings hub.

pkill -x rofi && exit 0
command -v bluetoothctl >/dev/null 2>&1 || { notify-send -a crimson -u critical "Bluetooth" "bluetoothctl (BlueZ) is not installed"; exit 1; }

theme="$HOME/.config/rofi/themes/menu.rasi"
red='#ff2a4f' dim='#5c4f55' sub='#8b7d83' green='#7bd88f'

note() { notify-send -a crimson -i bluetooth -t 3000 "Bluetooth" "$@"; }
esc()  { local s="${1//&/&amp;}"; s="${s//</&lt;}"; printf '%s' "${s//>/&gt;}"; }
bt()   { bluetoothctl "$@" 2>/dev/null; }

pick() {  # pick <prompt> <message>  (rows on stdin: "id<TAB>markup")
    rofi -dmenu -i -markup-rows -p "$1" -mesg "$2" \
        -display-columns 2 -display-column-separator $'\t' \
        -theme "$theme" -theme-str 'window { width: 600px; } listview { lines: 14; }'
}

powered()   { bt show | grep -q 'Powered: yes'; }
info()      { bt info "$1"; }                     # info <mac>
prop()      { sed -n "s/^\s*$2: //p" <<<"$1" | head -n1; }   # prop <info> <key>

icon() {  # BlueZ "Icon" property → glyph
    case "$1" in
        audio-headset|audio-headphones) printf '' ;;
        audio-card|audio-speaker*)      printf '' ;;
        input-mouse)                    printf '' ;;
        input-keyboard)                 printf '' ;;
        input-gaming)                   printf '' ;;
        phone)                          printf '' ;;
        computer)                       printf '' ;;
        video-display)                  printf '' ;;
        *)                              printf '' ;;
    esac
}

power_on() {
    # Soft-blocked adapters (airplane mode, blueman) won't power on otherwise
    rfkill unblock bluetooth 2>/dev/null
    for _ in 1 2 3 4 5; do bt power on >/dev/null && powered && return 0; sleep 0.4; done
    return 1
}

# ─── device submenu ──────────────────────────────────────────────────────────
device_menu() {  # device_menu <mac>
    local mac="$1" i name conn trusted rows c
    i="$(info "$mac")"
    name="$(prop "$i" Name)"; name="${name:-$mac}"
    conn="$(prop "$i" Connected)"; trusted="$(prop "$i" Trusted)"
    rows="$(
        if [[ "$conn" == yes ]]; then printf 'disc\t   Disconnect\n'
        else                          printf 'conn\t   Connect\n'; fi
        if [[ "$trusted" == yes ]]; then printf 'untrust\t   Stop auto-connecting  <span color="%s">(untrust)</span>\n' "$dim"
        else                             printf 'trust\t   Auto-connect  <span color="%s">(trust)</span>\n' "$dim"; fi
        printf 'forget\t   Forget this device\n'
        printf 'back\t   Back\n'
    )"
    c="$(printf '%s\n' "$rows" | pick "$name" "$mac · $([[ $conn == yes ]] && echo connected || echo not connected)")" || return
    case "${c%%$'\t'*}" in
        conn)    note "Connecting to $name…"
                 bt --timeout 15 connect "$mac" | grep -q 'Connection successful' \
                     && note "Connected to $name" || note -u critical "Could not connect to $name (is it on and in range?)" ;;
        disc)    bt disconnect "$mac" >/dev/null && note "Disconnected $name" ;;
        trust)   bt trust "$mac" >/dev/null && note "$name will connect automatically" ;;
        untrust) bt untrust "$mac" >/dev/null && note "$name won't connect automatically" ;;
        forget)  bt remove "$mac" >/dev/null && note "Forgot $name" ;;
        back)    exec "$0" ;;
    esac
}

# ─── pair a new device ───────────────────────────────────────────────────────
pair_menu() {
    local rows c mac name
    note "Scanning for 10 seconds… put your device in pairing mode"
    bt --timeout 10 scan on >/dev/null
    rows="$(
        paired="$(bt devices Paired | awk '{ print $2 }')"
        bt devices | while read -r _ mac name; do
            grep -qx "$mac" <<<"$paired" && continue
            # nameless entries are just the MAC with dashes: skip them
            [[ -z "$name" || "$name" == "${mac//:/-}" ]] && continue
            printf 'new:%s\t%s   %s  <span color="%s">%s</span>\n' \
                "$mac" "$(icon "$(prop "$(info "$mac")" Icon)")" "$(esc "$name")" "$dim" "$mac"
        done
        printf 'again\t   Scan again\n'
        printf 'back\t   Back\n'
    )"
    c="$(printf '%s\n' "$rows" | pick "pair" "Devices nearby · pick one to pair")" || return
    case "${c%%$'\t'*}" in
        again) pair_menu; return ;;
        back)  exec "$0" ;;
    esac
    mac="${c%%$'\t'*}"; mac="${mac#new:}"
    name="$(prop "$(info "$mac")" Name)"; name="${name:-$mac}"
    note "Pairing with $name… confirm on the device if asked"
    if bt --timeout 30 pair "$mac" | grep -q 'Pairing successful'; then
        bt trust "$mac" >/dev/null
        bt --timeout 15 connect "$mac" | grep -q 'Connection successful' \
            && note "Paired and connected: $name" || note "Paired with $name (connect it from the menu)"
    else
        note -u critical "Pairing with $name failed"
    fi
}

# ─── main menu ───────────────────────────────────────────────────────────────
adapter="$(bt show)"
[[ -z "$adapter" ]] && { note -u critical "No Bluetooth adapter found"; exit 1; }

rows="$(
    printf 'noop\t<span color="%s">── bluetooth</span>\n' "$dim"
    if powered; then
        printf 'power\t   Bluetooth   <span color="%s">on · turn off</span>\n' "$green"

        printf 'noop\t<span color="%s">── devices</span>\n' "$dim"
        found=0
        # connected devices first, then the rest of the paired ones
        while read -r _ mac name; do
            [[ -z "$mac" ]] && continue
            found=1
            i="$(info "$mac")"
            ic="$(icon "$(prop "$i" Icon)")"
            if [[ "$(prop "$i" Connected)" == yes ]]; then
                bat="$(prop "$i" 'Battery Percentage' | sed -n 's/.*(\([0-9]*\)).*/\1/p')"
                printf '0\tdev:%s\t%s   <b><span color="%s">%s</span></b>  <span color="%s">connected%s</span>\n' \
                    "$mac" "$ic" "$red" "$(esc "$name")" "$green" "${bat:+ · $bat%}"
            else
                printf '1\tdev:%s\t%s   %s  <span color="%s">paired</span>\n' "$mac" "$ic" "$(esc "$name")" "$dim"
            fi
        done < <(bt devices Paired) | sort -t$'\t' -k1,1n | cut -f2-
        [[ -z "$(bt devices Paired)" ]] && printf 'noop\t   <span color="%s">no paired devices yet</span>\n' "$dim"

        printf 'pair\t   Pair a new device\n'
        if grep -q 'Discoverable: yes' <<<"$adapter"; then
            printf 'disc\t   Visible to other devices   <span color="%s">on · turn off</span>\n' "$green"
        else
            printf 'disc\t   Visible to other devices   <span color="%s">off · turn on</span>\n' "$dim"
        fi
    else
        printf 'power\t   Bluetooth   <span color="%s">off · turn on</span>\n' "$dim"
    fi

    printf 'noop\t<span color="%s">── more</span>\n' "$dim"
    command -v blueman-manager >/dev/null && printf 'manager\t   Bluetooth manager (advanced)\n'
    command -v pavucontrol >/dev/null     && printf 'audio\t   Audio output (headphones, speakers)\n'
)"

status="off"
if powered; then
    status="$(bt devices Connected | cut -d' ' -f3- | paste -sd'·' | sed 's/·/ · /g')"
    status="on${status:+ · $status}"
fi
choice="$(printf '%s\n' "$rows" | pick "bluetooth" "$status")" || exit 0
id="${choice%%$'\t'*}"

case "$id" in
    noop)    exec "$0" ;;
    power)   if powered; then bt power off >/dev/null && note "Turned off"
             else power_on && note "Turned on" && exec "$0" || note -u critical "Could not turn Bluetooth on"; fi ;;
    dev:*)   device_menu "${id#dev:}" ;;
    pair)    pair_menu ;;
    disc)    if grep -q 'Discoverable: yes' <<<"$adapter"; then bt discoverable off >/dev/null && note "Hidden from other devices"
             else bt discoverable on >/dev/null && note "Visible to other devices for 3 minutes"; fi ;;
    manager) exec blueman-manager ;;
    audio)   exec pavucontrol ;;
esac
