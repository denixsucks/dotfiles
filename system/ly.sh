#!/usr/bin/env bash
set -euo pipefail

mkdir -p /etc/ly/wayland-sessions
ln -sfn /usr/share/wayland-sessions/hyprland.desktop /etc/ly/wayland-sessions/hyprland.desktop

C=/etc/ly/config.ini
sed -i \
    -e 's|^bigclock = .*|bigclock = en|' \
    -e 's|^waylandsessions = .*|waylandsessions = /etc/ly/wayland-sessions|' \
    -e 's|^xsessions = .*|xsessions = null|' \
    -e 's|^xinitrc = .*|xinitrc = null|' \
    -e 's|^shell = .*|shell = false|' \
    "$C"

# Look: matches the `minimal` theme (near-black, off-white, pink accent).
# Colours are 0xSSRRGGBB; SS=01 is bold. The console font can't be changed here.
sed -i \
    -e 's|^animation = .*|animation = none|' \
    -e 's|^bg = .*|bg = 0x00141416|' \
    -e 's|^fg = .*|fg = 0x00F2F2F2|' \
    -e 's|^border_fg = .*|border_fg = 0x00E93A9A|' \
    -e 's|^error_fg = .*|error_fg = 0x01FF5F6D|' \
    -e 's|^error_bg = .*|error_bg = 0x00141416|' \
    -e 's|^bigclock_seconds = .*|bigclock_seconds = false|' \
    -e 's|^clock = .*|clock = null|' \
    -e 's|^hide_version_string = .*|hide_version_string = true|' \
    -e 's|^hide_key_hints = .*|hide_key_hints = true|' \
    -e 's|^text_in_center = .*|text_in_center = true|' \
    -e 's|^input_len = .*|input_len = 30|' \
    -e 's|^margin_box_h = .*|margin_box_h = 3|' \
    -e 's|^margin_box_v = .*|margin_box_v = 2|' \
    -e 's|^numlock = .*|numlock = true|' \
    "$C"

for unit in ly@tty4.service plasmalogin.service getty@tty2.service; do
    systemctl disable "$unit" 2>/dev/null || true
done
systemctl enable ly@tty2.service

grep -E '^(animation|bigclock|bg|fg|border_fg|error_fg|hide_version_string|hide_key_hints|text_in_center|numlock|waylandsessions|xsessions|xinitrc|shell) =' "$C"
ls -la /etc/ly/wayland-sessions
systemctl is-enabled ly@tty2.service ly@tty4.service getty@tty2.service plasmalogin.service || true
