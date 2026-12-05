#!/usr/bin/env bash
color=$(hyprpicker) || exit 0
[ -n "$color" ] || exit 0
printf %s "$color" | wl-copy
img=/tmp/colorpicker.png
magick -size 100x100 xc:none -fill "$color" -draw "roundRectangle 0,0 100,100 15,15" "$img"
notify-send -i "$img" 'Color Copied' "$color"
