#!/usr/bin/env bash
# Crimson · emoji picker. Types the emoji into the focused window and copies
# it to the clipboard.
#
# Uses the best tool available:
#   1. rofimoji             (Arch, Fedora, Debian…; not in Ubuntu / Mint repos)
#   2. the rofi-emoji plugin
#   3. built in: a list made from Python's Unicode database, cached in
#      ~/.cache/crimson/emoji.txt, shown with rofi -dmenu. Needs only python3.

pkill -x rofi && exit 0

theme="$HOME/.config/rofi/themes/menu.rasi"

if command -v rofimoji >/dev/null 2>&1; then
    exec rofimoji --selector rofi --selector-args="-theme $theme" --skin-tone neutral
fi

if compgen -G "/usr/lib*/rofi/emoji.so" >/dev/null || compgen -G "/usr/lib/*/rofi/emoji.so" >/dev/null; then
    exec rofi -modi emoji -show emoji -theme "$theme"
fi

# ─── Built-in picker ─────────────────────────────────────────────────────────
cache="${XDG_CACHE_HOME:-$HOME/.cache}/crimson/emoji.txt"
if [[ ! -s "$cache" ]]; then
    mkdir -p "${cache%/*}"
    python3 -I - >"$cache" <<'PY' || { rm -f "$cache"; notify-send -a crimson -u critical "Emoji picker" "python3 is needed to build the emoji list"; exit 1; }
import unicodedata as u
ranges = [(0x1F300, 0x1F5FF), (0x1F600, 0x1F64F), (0x1F680, 0x1F6FF),
          (0x1F900, 0x1F9FF), (0x1FA70, 0x1FAFF), (0x2600, 0x27BF),
          (0x2B00, 0x2BFF), (0x1F004, 0x1F004), (0x1F0CF, 0x1F0CF)]
skip = range(0x1F3FB, 0x1F400)            # skin-tone modifiers
for lo, hi in ranges:
    for cp in range(lo, hi + 1):
        if cp in skip:
            continue
        name = u.name(chr(cp), "")
        if not name or u.category(chr(cp)) != "So":
            continue
        ch = chr(cp)
        if cp < 0x1F000:                  # old symbols: ask for emoji style
            ch += "️"
        print(f"{ch}  {name.lower()}")
PY
fi

choice="$(rofi -dmenu -i -p "emoji" -theme "$theme" <"$cache")" || exit 0
emoji="${choice%%  *}"
[[ -z "$emoji" ]] && exit 0

printf '%s' "$emoji" | wl-copy
# rofi has closed; give focus a moment to return, then type it
if command -v wtype >/dev/null 2>&1; then
    sleep 0.15
    wtype -- "$emoji" 2>/dev/null
fi
