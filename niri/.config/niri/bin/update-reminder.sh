#!/usr/bin/env bash
# Remind (at most weekly) that the system should be updated.
sleep 10
dir="${XDG_STATE_HOME:-$HOME/.local/state}"
file="$dir/update-reminder.last"
now=$(date +%s)
last=$(cat "$file" 2>/dev/null || echo 0)
((now - last < 604800)) && exit 0
mkdir -p "$dir"
echo "$now" >"$file"
notify-send -i "$HOME/.config/hypr/assets/logo.png" 'NixOS Update Reminder' "It's been a week since your last update."
