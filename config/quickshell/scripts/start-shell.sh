#!/usr/bin/env bash

# On Fedora, queue the portal backends only after D-Bus and systemd know this session.
# The shell can start while the backends initialise.
if [ -f /etc/fedora-release ] && [ -n "${WAYLAND_DISPLAY:-}" ] && [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
    if dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE; then
        systemctl --user start --no-block xdg-desktop-portal-gtk.service xdg-desktop-portal-hyprland.service
    fi
fi

exec qs
