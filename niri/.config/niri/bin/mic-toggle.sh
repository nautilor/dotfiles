#!/usr/bin/env bash
# Mute every real microphone when any is live, otherwise unmute them all.
ids=$(pactl list short sources 2>/dev/null | awk '!/monitor/ {print $1}')
target=0
for id in $ids; do
	[ "$(pactl get-source-mute "$id" | awk '{print $2}')" = no ] && target=1
done
for id in $ids; do pactl set-source-mute "$id" "$target"; done
