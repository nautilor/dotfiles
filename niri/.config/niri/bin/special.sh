#!/usr/bin/env bash
# Toggle the "special" workspace.
current=$(niri msg --json workspaces | jq -r '.[] | select(.is_focused) | .name')
if [[ $current == special ]]; then
	niri msg action focus-workspace-previous
else
	niri msg action focus-workspace special
fi
