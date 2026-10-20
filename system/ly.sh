#!/usr/bin/env bash
set -euo pipefail

mkdir -p /etc/ly/wayland-sessions
ln -sfn /usr/share/wayland-sessions/hyprland.desktop /etc/ly/wayland-sessions/hyprland.desktop

C=/etc/ly/config.ini
sed -i \
    -e 's|^animation = .*|animation = doom|' \
    -e 's|^bigclock = .*|bigclock = en|' \
    -e 's|^waylandsessions = .*|waylandsessions = /etc/ly/wayland-sessions|' \
    -e 's|^xsessions = .*|xsessions = null|' \
    -e 's|^xinitrc = .*|xinitrc = null|' \
    -e 's|^shell = .*|shell = false|' \
    "$C"

for unit in ly@tty4.service plasmalogin.service getty@tty2.service; do
    systemctl disable "$unit" 2>/dev/null || true
done
systemctl enable ly@tty2.service

grep -E '^(animation|bigclock|waylandsessions|xsessions|xinitrc|shell) =' "$C"
ls -la /etc/ly/wayland-sessions
systemctl is-enabled ly@tty2.service ly@tty4.service getty@tty2.service plasmalogin.service || true
