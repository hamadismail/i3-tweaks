#!/usr/bin/env bash
# Crimson · terminal launcher used by every keybind, bar module and menu.
#   term.sh                     normal terminal
#   term.sh --float [cmd…]      floating, centered (app_id floating_term)
#   term.sh --dropdown          scratchpad drop-down (app_id dropdown_term)
#   term.sh [-e] cmd args…      run a command
# Prefers foot (instant windows via `foot --server`), falls back to alacritty.

app_id=""
case "$1" in
    --float)    app_id="floating_term"; shift ;;
    --dropdown) app_id="dropdown_term"; shift ;;
esac
[[ "$1" == "-e" || "$1" == "--" ]] && shift

if command -v foot >/dev/null 2>&1; then
    args=()
    [[ -n "$app_id" ]] && args+=(--app-id "$app_id")
    sock="${XDG_RUNTIME_DIR:-/run/user/$UID}/foot-${WAYLAND_DISPLAY:-wayland-0}.sock"
    if [[ -S "$sock" ]] && command -v footclient >/dev/null 2>&1; then
        exec footclient "${args[@]}" "$@"
    fi
    exec foot "${args[@]}" "$@"
fi

args=()
[[ -n "$app_id" ]] && args+=(--class "$app_id")
(( $# )) && args+=(-e "$@")
exec alacritty "${args[@]}"
