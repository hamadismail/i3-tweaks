#!/usr/bin/env bash
# Crimson · start whichever polkit authentication agent is installed.

for agent in \
    /usr/lib/policykit-1-gnome/polkit-gnome-authentication-agent-1 \
    /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1 \
    /usr/libexec/polkit-gnome-authentication-agent-1 \
    /usr/lib/x86_64-linux-gnu/libexec/polkit-gnome-authentication-agent-1 \
    /usr/libexec/polkit-mate-authentication-agent-1 \
    /usr/lib/mate-polkit/polkit-mate-authentication-agent-1 \
    /usr/lib/x86_64-linux-gnu/libexec/polkit-kde-authentication-agent-1 \
    /usr/lib/polkit-kde-authentication-agent-1 \
    /usr/libexec/kf6/polkit-kde-authentication-agent-1
do
    [[ -x "$agent" ]] && exec "$agent"
done

command -v lxpolkit >/dev/null 2>&1 && exec lxpolkit
echo "polkit.sh: no polkit agent found" >&2
exit 1
