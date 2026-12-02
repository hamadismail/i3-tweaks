#!/usr/bin/env bash
# Crimson · apply GTK / libadwaita appearance on Wayland.
# GTK apps on Wayland read these from gsettings, not from settings.ini.

# X11/XWayland apps: text size (Xft.dpi) chosen in the display menu (Super+o)
if [[ -f "$HOME/.Xresources" && -n "${DISPLAY:-}" ]] && command -v xrdb >/dev/null 2>&1; then
    xrdb -merge "$HOME/.Xresources"
fi

command -v gsettings >/dev/null 2>&1 || exit 0

schema="org.gnome.desktop.interface"

has_theme()  { [[ -d "$HOME/.themes/$1" || -d "$HOME/.local/share/themes/$1" || -d "/usr/share/themes/$1" ]]; }
has_icons()  { [[ -d "$HOME/.icons/$1" || -d "$HOME/.local/share/icons/$1" || -d "/usr/share/icons/$1" ]]; }
set_key()    { gsettings writable "$schema" "$1" >/dev/null 2>&1 && gsettings set "$schema" "$1" "$2"; }

gtk_theme="Adwaita-dark"
icon_theme="Papirus-Dark";            has_icons "$icon_theme"   || icon_theme="Adwaita"
cursor_theme="Bibata-Modern-Classic"; has_icons "$cursor_theme" || cursor_theme="Adwaita"
has_theme "$gtk_theme" || gtk_theme="Adwaita"

set_key gtk-theme           "$gtk_theme"
set_key icon-theme          "$icon_theme"
set_key cursor-theme        "$cursor_theme"
set_key cursor-size         24
set_key color-scheme        "prefer-dark"
set_key accent-color        "red"
set_key monospace-font-name "Iosevka Nerd Font 11"

# Interface font (Chrome's tabs & menus, GTK apps). Pick the best screen font
# installed; a stale value like "Bitstream Vera Sans" renders soft at small sizes.
for ui in "Inter" "Adwaita Sans" "Ubuntu Sans" "Noto Sans" "Cantarell"; do
    if fc-list "$ui" family 2>/dev/null | grep -q .; then
        set_key font-name          "$ui 11"
        set_key document-font-name "$ui 11"
        break
    fi
done
set_key font-antialiasing   "rgba"
set_key enable-animations   true

# No minimize/maximize buttons in a tiling WM
gsettings set org.gnome.desktop.wm.preferences button-layout ':' 2>/dev/null

# No Bluetooth icon in the bar: blueman-applet keeps running (pairing prompts,
# auto-connect) but without its tray icon. Bluetooth lives in the settings hub.
gsettings set org.blueman.general plugin-list "['!StatusIcon', '!StatusNotifierItem']" 2>/dev/null

# Keep sway's cursor in sync if the preferred one is missing
[[ "$cursor_theme" != "Bibata-Modern-Classic" ]] && swaymsg "seat seat0 xcursor_theme $cursor_theme 24" >/dev/null 2>&1
exit 0
