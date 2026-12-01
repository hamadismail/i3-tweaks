#!/usr/bin/env bash
# Crimson · rofi launcher.  Usage: launcher.sh [drun|run|filebrowser]
# Pressing the shortcut again while rofi is open closes it.

pkill -x rofi && exit 0
exec rofi -show "${1:-drun}"
