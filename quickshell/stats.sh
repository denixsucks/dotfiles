#!/usr/bin/env bash
state="${XDG_RUNTIME_DIR:-/tmp}/qs-stats"

read -r _ u n s idle iow irq sirq st _ < /proc/stat
total=$((u + n + s + idle + iow + irq + sirq + st))
busy_idle=$((idle + iow))

iface=$(ip route show default 2>/dev/null | awk '{print $5; exit}')
rx=0 tx=0
if [[ -n "$iface" ]]; then
    rx=$(< "/sys/class/net/$iface/statistics/rx_bytes")
    tx=$(< "/sys/class/net/$iface/statistics/tx_bytes")
fi
now=$(date +%s%N)

cpu=0 down=0 up=0
if [[ -f "$state" ]]; then
    read -r ptotal pidle prx ptx pnow < "$state"
    dt=$((total - ptotal))
    (( dt > 0 )) && cpu=$(( (100 * (dt - (busy_idle - pidle))) / dt ))
    ns=$((now - pnow))
    if (( ns > 0 )); then
        down=$(( (rx - prx) * 1000000000 / ns ))
        up=$(( (tx - ptx) * 1000000000 / ns ))
    fi
fi
echo "$total $busy_idle $rx $tx $now" > "$state"

cputemp=$(( $(cat /sys/bus/pci/devices/0000:00:18.3/hwmon/hwmon*/temp1_input 2>/dev/null || echo 0) / 1000 ))
gpu=/sys/bus/pci/devices/0000:03:00.0
gpubusy=$(cat "$gpu/gpu_busy_percent" 2>/dev/null || echo 0)
gputemp=$(( $(cat "$gpu"/hwmon/hwmon*/temp1_input 2>/dev/null || echo 0) / 1000 ))

read -r memtotal memavail < <(awk '/^MemTotal/{t=$2} /^MemAvailable/{a=$2} END{print t, a}' /proc/meminfo)
ram=$(( 100 * (memtotal - memavail) / memtotal ))

printf '{"cpu":%d,"cputemp":%d,"gpu":%d,"gputemp":%d,"ram":%d,"down":%d,"up":%d}\n' \
    "$cpu" "$cputemp" "$gpubusy" "$gputemp" "$ram" "$down" "$up"
