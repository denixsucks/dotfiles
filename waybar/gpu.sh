#!/usr/bin/env bash
dev=/sys/bus/pci/devices/0000:03:00.0
busy=$(cat "$dev/gpu_busy_percent" 2>/dev/null || echo 0)
temp=$(cat "$dev"/hwmon/hwmon*/temp1_input 2>/dev/null | head -1)
temp=$(( ${temp:-0} / 1000 ))
printf '{"text":"<span color=\\"#e93a9a\\">gpu</span> %s%% %s°","tooltip":"RX 9070 XT"}\n' "$busy" "$temp"
