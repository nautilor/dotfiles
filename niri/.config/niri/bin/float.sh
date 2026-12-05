#!/usr/bin/env bash
# Toggle floating; freshly floated windows get a sensible size and are centered.
niri msg action toggle-window-floating
read -r floating app < <(niri msg --json focused-window | jq -r '"\(.is_floating) \(.app_id)"')
[[ $floating == true ]] || exit 0
w=1300 h=800
[[ $app == *kitty ]] && w=800 h=600
niri msg action set-window-width "$w"
niri msg action set-window-height "$h"
niri msg action center-window
