#!/usr/bin/env bash
# Crimson · searchable keybinding cheatsheet.
# Reads "#> Category | Description [| Keys]" comments in config.d/*.conf.
# Picking an entry runs that binding's command.

pkill -x rofi && exit 0

conf_dir="${XDG_CONFIG_HOME:-$HOME/.config}/sway/config.d"

entries="$(awk '
function expand(s,   out, i, n, c, j, name) {
    out = ""; i = 1; n = length(s)
    while (i <= n) {
        c = substr(s, i, 1)
        if (c == "$") {
            j = i + 1
            while (j <= n && substr(s, j, 1) ~ /[A-Za-z0-9_]/) j++
            name = substr(s, i + 1, j - i - 1)
            out = out ((name in vars) ? vars[name] : "$" name)
            i = j
        } else { out = out c; i++ }
    }
    return out
}
function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
function pretty(k,   parts, n, i, p, out) {
    n = split(k, parts, "+"); out = ""
    for (i = 1; i <= n; i++) {
        p = parts[i]
        if (p == "Mod4") p = "Super"; else if (p == "Mod1") p = "Alt"
        else if (p == "Return") p = "Enter"; else if (p == "grave") p = "`"
        else if (p == "period") p = "."; else if (p == "slash") p = "/"
        else if (p == "minus") p = "-"; else if (p == "equal") p = "="
        else if (p == "bracketleft") p = "["; else if (p == "bracketright") p = "]"
        else if (p == "space") p = "Space"; else if (p == "BackSpace") p = "Backspace"
        else if (p == "button4") p = "Wheel"; else if (p == "button5") p = "Wheel"
        else if (length(p) == 1) p = toupper(p)
        out = out (i > 1 ? " + " : "") p
    }
    return out
}
/^[ \t]*set[ \t]+\$/ {
    line = $0; sub(/^[ \t]*set[ \t]+\$/, "", line)
    name = line; sub(/[ \t].*/, "", name)
    val = line; sub(/^[^ \t]+[ \t]+/, "", val)
    vars[name] = expand(val); next
}
/^#>/ {
    line = $0; sub(/^#>[ \t]*/, "", line)
    nf = split(line, f, "|")
    cat = trim(f[1]); desc = trim(f[2]); keys = (nf >= 3) ? trim(f[3]) : ""
    pending = 1; next
}
pending && /^[ \t]*bindsym/ {
    line = $0; sub(/^[ \t]*bindsym[ \t]+/, "", line)
    while (line ~ /^--/) sub(/^--[^ \t]+[ \t]+/, "", line)
    key = line; sub(/[ \t].*/, "", key)
    cmd = line; sub(/^[^ \t]+[ \t]+/, "", cmd)
    if (keys == "") keys = pretty(expand(key))
    printf "%s\t%-12s %-26s %s\n", expand(cmd), cat, keys, desc
    pending = 0
}
' "$conf_dir"/*.conf)"

choice="$(printf '%s\n' "$entries" | rofi -dmenu -i -p "keys" \
    -display-columns 2 -display-column-separator $'\t' \
    -mesg "Enter runs the selected action" \
    -theme ~/.config/rofi/themes/menu.rasi \
    -theme-str 'window { width: 860px; }')" || exit 0

cmd="${choice%%$'\t'*}"
[[ -n "$cmd" ]] && swaymsg -- "$cmd" >/dev/null
