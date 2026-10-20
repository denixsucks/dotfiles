#!/usr/bin/env bash
n="$1"
read -r _ active occupied < <(grep "^${WAYBAR_OUTPUT_NAME:-DP-1} " "${XDG_RUNTIME_DIR:-/tmp}/hypr-tags" 2>/dev/null)
class=empty
[[ "$occupied" == *",$n,"* ]] && class=occupied
[[ "$active" == "$n" ]] && class=active
printf '{"text":"%s","class":"%s"}\n' "$n" "$class"
