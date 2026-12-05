#!/usr/bin/env bash
# fzf menu (in a kitty window) over ~/.config/utils/bin.
base="$HOME/.config/utils/bin"
src="$HOME/.config/utils/source.sh"
mkdir -p "$base"
touch "$src"
exec kitty --class fzf_utils -e env BASE_PATH="$base" SOURCE_FILE="$src" bash -c '
	source "$SOURCE_FILE"
	selected=$(find "$BASE_PATH" -maxdepth 1 -type f -executable -printf "%f\n" | fzf --prompt="Select an option: " --border)
	[ -n "$selected" ] && "$BASE_PATH/$selected"'
