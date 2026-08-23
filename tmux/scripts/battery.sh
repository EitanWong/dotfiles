#!/usr/bin/env sh
# tmux battery display: icon + percentage on macOS, Linux, and BSD.
set -eu

if command -v pmset >/dev/null 2>&1; then
  pmset -g batt 2>/dev/null | awk -F';' '
  NR==2{
    gsub(/.*\t/,""); s=$0; gsub(/;.*/,"",s)
    i=index($0,"charging")
    icon=(i>0 && substr($0,i-3,3)!="dis") ? "⚡" : "🔋"
    print icon " " s
  }'
  exit 0
fi

for battery in /sys/class/power_supply/BAT*; do
  [ -r "$battery/capacity" ] || continue
  capacity=$(cat "$battery/capacity")
  status=$(cat "$battery/status" 2>/dev/null || true)
  icon="🔋"
  [ "$status" = Charging ] && icon="⚡"
  printf '%s %s%%\n' "$icon" "$capacity"
  exit 0
done

printf '🔋 ?%%\n'
