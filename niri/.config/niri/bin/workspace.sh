#!/usr/bin/env bash
# usage: workspace.sh focus|move q|w|e|r|t
# Same keys address 1-5 on the laptop panel and 6-9 on an external display.
output=$(niri msg --json focused-output | jq -r .name)
case $2 in q) n=1 ;; w) n=2 ;; e) n=3 ;; r) n=4 ;; t) n=5 ;; *) exit 1 ;; esac
if [[ ! $output =~ ^(eDP|LVDS) ]]; then
	n=$((n + 5))
	((n > 9)) && n=9
	# pull the workspace over, whichever connector the display uses
	niri msg action move-workspace-to-monitor --reference "ws$n" "$output"
fi
case $1 in
	focus) niri msg action focus-workspace "ws$n" ;;
	move) niri msg action move-window-to-workspace --focus false "ws$n" ;;
esac
