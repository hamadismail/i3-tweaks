#!/usr/bin/env bash
# Crimson · clipboard history (cliphist).
#   Enter        copy entry back to the clipboard
#   Ctrl+Delete  delete the highlighted entry
#   Alt+Delete   wipe the whole history

pkill -x rofi && exit 0

while true; do
    choice="$(cliphist list | rofi -dmenu -i -p "clipboard" \
        -display-columns 2 \
        -mesg "Enter: copy  ·  Ctrl+Del: delete  ·  Alt+Del: wipe all" \
        -kb-custom-1 "Control+Delete" -kb-custom-2 "Alt+Delete" \
        -theme ~/.config/rofi/themes/menu.rasi)"
    code=$?

    case $code in
        0)  [[ -n "$choice" ]] && printf '%s' "$choice" | cliphist decode | wl-copy
            exit 0 ;;
        10) printf '%s' "$choice" | cliphist delete ;;     # loop and reopen
        11) cliphist wipe
            notify-send -a crimson "Clipboard" "History wiped"
            exit 0 ;;
        *)  exit 0 ;;
    esac
done
