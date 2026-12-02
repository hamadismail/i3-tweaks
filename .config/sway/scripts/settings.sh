#!/usr/bin/env bash
# Crimson · settings hub — every tweak in one searchable menu.
#   settings.sh           main menu (waybar gear, Super+comma)
#   settings.sh configs   "edit config files" submenu
# Entries for tools that aren't installed are hidden. Toggles show their state.

pkill -x rofi && exit 0

S="$HOME/.config/sway/scripts"
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/crimson"
have() { command -v "$1" >/dev/null 2>&1; }

term_hold() {  # run a command in a floating terminal and wait for Enter
    "$S/term.sh" --float sh -c "$1"'; printf "\n\033[2mPress Enter to close\033[0m"; read -r _'
}

open_editor() {
    if have code; then code "$@"
    elif [[ -n "${EDITOR:-}" ]]; then "$S/term.sh" --float "$EDITOR" "$@"
    else "$S/term.sh" --float nano "$@"
    fi
}

# ── state shown next to entries ──────────────────────────────────────────────
on_off() { if "$@" >/dev/null 2>&1; then echo "on"; else echo "off"; fi; }
night="$(on_off pgrep -x wlsunset)"
dnd="off"; [[ "$(swaync-client -D 2>/dev/null)" == true ]] && dnd="on"
tz="$(timedatectl show -p Timezone --value 2>/dev/null)"
ntp="off"; [[ "$(timedatectl show -p NTP --value 2>/dev/null)" == yes ]] && ntp="on"
out="$(swaymsg -t get_outputs -r 2>/dev/null | jq -r '.[] | select(.focused) | "\(.name) · \(.current_mode.width)x\(.current_mode.height) · scale \(.scale)"' 2>/dev/null)"
profile=""; have powerprofilesctl && profile="$(powerprofilesctl get 2>/dev/null)"
repo="$(cat "$STATE/repo" 2>/dev/null)"

# ── menu: "id<TAB>icon  label  · state" ──────────────────────────────────────
menu_main() {
    local i
    row() { printf '%s\t%s   %-30s %s\n' "$1" "$2" "$3" "${4:+· $4}"; }
    sec() { printf 'noop\t%s\n' "── $1"; }

    sec "appearance"
    row wallpaper  $'' "Wallpaper"                  "pick"
    row wallrand   $'' "Random wallpaper"
    row display    $'' "Display scale & resolution" "${out:-}"
    have wdisplays    && row layout  $'' "Monitor layout"   "wdisplays"
    have nwg-displays && row layout2 $'' "Monitor layout"   "nwg-displays"
    have nwg-look     && row gtk     $'' "GTK theme, icons & fonts" "nwg-look"
    row night      $'' "Night light"                "$night"

    sec "system"
    row timezone   $'' "Timezone"                   "$tz"
    row ntp        $'' "Automatic time sync (NTP)"  "$ntp"
    [[ -n "$profile" ]] && row profile $'' "Power profile" "$profile"
    have ibus-setup   && row ibus    $'' "Input method (IBus)"
    [[ -x "$repo/update.sh" ]] && row crimson $'' "Update Crimson"     "update.sh"
    row packages   $'' "Update system packages"

    sec "connectivity"
    row network    $'' "Wi-Fi & network"            "networks · wired"
    have nm-connection-editor && row netadv $'' "Network connections (advanced)"
    have bluetoothctl        && row bt     $'' "Bluetooth"            "devices · pair"
    have pavucontrol          && row audio  $'' "Audio devices & volume"

    sec "notifications"
    row dnd        $'' "Do not disturb"             "$dnd"
    row notif      $'' "Notification center"
    row clear      $'' "Clear all notifications"

    sec "tools"
    row keys       $'' "Keyboard shortcuts"         "Super + /"
    row configs    $'' "Edit config files"          "submenu"
    row reload     $'' "Reload Sway"
    row xwayland   $'\uf06e' "Which apps are blurry?"     "XWayland check"
    row info       $'' "System info"                "fastfetch"
    row logs       $'' "Session logs"
    row shots      $'' "Screenshots folder"
    row power      $'' "Power menu"
}

menu_configs() {
    row() { printf '%s\t%s   %s\n' "$1" "$2" "$3"; }
    row cfg:sway      $'' "Sway (keybinds, rules, autostart…)"
    row cfg:local     $'' "Sway: this machine only (99-local.conf)"
    row cfg:waybar    $'' "Waybar (bar layout & style)"
    row cfg:rofi      $'' "Rofi (menus)"
    row cfg:swaync    $'' "Notifications (swaync)"
    row cfg:zsh       $'' "Zsh"
    row cfg:ziplocal  $'' "Zsh: this machine only (local.zsh)"
    row cfg:foot      $'' "Terminal (foot)"
    row cfg:starship  $'' "Prompt (starship)"
}

pick() {  # pick <menu-fn> <prompt> <message>
    "$1" | rofi -dmenu -i -p "$2" -mesg "$3" \
        -display-columns 2 -display-column-separator $'\t' \
        -theme ~/.config/rofi/themes/menu.rasi \
        -theme-str 'window { width: 640px; } listview { lines: 14; }'
}

if [[ "${1:-}" == configs ]]; then
    choice="$(pick menu_configs "configs" "Saved changes apply after Super+Shift+c (waybar & rofi: instantly)")" || exit 0
else
    choice="$(pick menu_main "settings" "${tz:-?}  ·  night light $night  ·  do not disturb $dnd")" || exit 0
fi
id="${choice%%$'\t'*}"

case "$id" in
    wallpaper) exec "$S/wallpaper.sh" pick ;;
    wallrand)  exec "$S/wallpaper.sh" random ;;
    display)   exec "$S/display.sh" ;;
    layout)    exec wdisplays ;;
    layout2)   exec nwg-displays ;;
    gtk)       exec nwg-look ;;
    night)     exec "$S/nightlight.sh" toggle ;;

    timezone)  exec "$S/timezone.sh" ;;
    ntp)       [[ "$ntp" == on ]] && v=false || v=true
               if timedatectl set-ntp "$v"; then
                   notify-send -a crimson "Time sync" "Automatic time sync: $([[ $v == true ]] && echo on || echo off)"
               else
                   notify-send -a crimson -u critical "Time sync" "Not changed (authentication cancelled?)"
               fi ;;
    profile)   case "$profile" in
                   power-saver) next=balanced ;; balanced) next=performance ;; *) next=power-saver ;;
               esac
               powerprofilesctl set "$next" && notify-send -a crimson "Power profile" "$next" ;;
    ibus)      exec ibus-setup ;;
    crimson)   term_hold "cd '$repo' && ./update.sh" ;;
    packages)  exec "$S/term.sh" --float ~/.config/waybar/scripts/updates.sh run ;;

    network)   exec "$S/network.sh" ;;
    netadv)    exec nm-connection-editor ;;
    bt)        exec "$S/bluetooth.sh" ;;
    audio)     exec pavucontrol ;;

    dnd)       swaync-client -d -sw >/dev/null ;;
    notif)     exec swaync-client -t -sw ;;
    clear)     exec swaync-client -C -sw ;;

    keys)      exec "$S/keybinds.sh" ;;
    configs)   exec "$0" configs ;;
    reload)    exec swaymsg reload ;;
    info)      term_hold "fastfetch" ;;
    xwayland)  term_hold "$S/xwayland-check.sh" ;;
    logs)      exec "$S/term.sh" --float less +F "$STATE/sway.log" ;;
    shots)     exec xdg-open "$(xdg-user-dir PICTURES 2>/dev/null || echo "$HOME/Pictures")/Screenshots" ;;
    power)     exec "$S/powermenu.sh" ;;

    cfg:sway)     open_editor "$HOME/.config/sway" ;;
    cfg:local)    touch "$HOME/.config/sway/config.d/99-local.conf"; open_editor "$HOME/.config/sway/config.d/99-local.conf" ;;
    cfg:waybar)   open_editor "$HOME/.config/waybar" ;;
    cfg:rofi)     open_editor "$HOME/.config/rofi" ;;
    cfg:swaync)   open_editor "$HOME/.config/swaync" ;;
    cfg:zsh)      open_editor "$HOME/.config/zsh" ;;
    cfg:ziplocal) touch "$HOME/.config/zsh/local.zsh"; open_editor "$HOME/.config/zsh/local.zsh" ;;
    cfg:foot)     open_editor "$HOME/.config/foot/foot.ini" ;;
    cfg:starship) open_editor "$HOME/.config/starship.toml" ;;

    noop|"")   exec "$0" ;;   # clicked a section header: reopen
esac
