#!/usr/bin/env bash
# Crimson · polkit authentication agent (the password dialog for admin actions:
# timezone, mounting disks, NetworkManager, GUI package installs…).
#
# Whichever agent is found runs under a supervisor that restarts it if it
# crashes, so admin prompts keep working for the whole session.

agents=(
    /usr/libexec/polkit-mate-authentication-agent-1
    /usr/lib/mate-polkit/polkit-mate-authentication-agent-1
    /usr/lib/x86_64-linux-gnu/libexec/polkit-mate-authentication-agent-1
    /usr/libexec/lxqt-policykit-agent
    /usr/bin/lxqt-policykit-agent
    /usr/lib/x86_64-linux-gnu/libexec/polkit-kde-authentication-agent-1
    /usr/lib/polkit-kde-authentication-agent-1
    /usr/libexec/kf6/polkit-kde-authentication-agent-1
    /usr/lib/policykit-1-gnome/polkit-gnome-authentication-agent-1
    /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1
    /usr/libexec/polkit-gnome-authentication-agent-1
    /usr/lib/x86_64-linux-gnu/libexec/polkit-gnome-authentication-agent-1
)

agent=""
for a in "${agents[@]}"; do
    [[ -x "$a" ]] && { agent="$a"; break; }
done
[[ -z "$agent" ]] && command -v lxpolkit >/dev/null 2>&1 && agent="$(command -v lxpolkit)"

if [[ -z "$agent" ]]; then
    notify-send -a crimson -u critical "No polkit agent" \
        "Admin password dialogs won't appear. Install one: sudo apt install mate-polkit"
    exit 1
fi

# The GTK agents are X11-era code: polkit-gnome calls gdk_x11_get_server_time()
# when it opens the dialog, which segfaults on a native Wayland GDK display
# (null function pointer). Running them through XWayland makes that call valid.
case "${agent##*/}" in
    polkit-gnome-*|polkit-mate-*|lxpolkit) export GDK_BACKEND=x11 ;;
esac

# Polkit allows one agent per session. If another one is already running
# (e.g. started by an XDG autostart entry), leave it alone instead of
# fighting it in a restart loop.
other_agent() { pgrep 'polkit-(gnome|mate|kde)-au|lxqt-policykit|lxpolkit' >/dev/null; }
other_agent && exit 0

# Only one supervisor per session
lock="${XDG_RUNTIME_DIR:-/tmp}/crimson-polkit.lock"
exec 9>"$lock"
flock -n 9 || exit 0

# Supervise: restart after a crash, but give up if it keeps dying instantly.
fails=0
while (( fails < 5 )); do
    start=$(date +%s)
    "$agent"
    code=$?
    [[ $code -eq 0 ]] && exit 0                 # clean exit (session ending)
    other_agent && exit 0                       # lost the race to another agent
    if (( $(date +%s) - start < 10 )); then fails=$((fails + 1)); else fails=0; fi
    echo "polkit.sh: ${agent##*/} exited ($code), restarting" >&2
    sleep 1
done

notify-send -a crimson -u critical "Polkit agent keeps crashing" \
    "${agent##*/} crashed 5 times. Try another agent: sudo apt install mate-polkit"
