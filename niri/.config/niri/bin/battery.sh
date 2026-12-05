#!/usr/bin/env bash
# Warn when the battery is low: check every 2 min, re-alert every 20 min.
last=0
while true; do
	level=$(cat /sys/class/power_supply/BAT1/capacity 2>/dev/null)
	now=$(date +%s)
	if [[ -n $level ]] && ((level <= 15 && now - last >= 1200)); then
		last=$now
		notify-send --urgency=CRITICAL -i battery-caution-symbolic 'Battery Low' "Level: $level%"
	fi
	sleep 120
done
