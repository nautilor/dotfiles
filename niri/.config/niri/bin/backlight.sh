#!/usr/bin/env bash
# Cycle the asusctl keyboard backlight: off -> low -> med -> high -> off.
state="${XDG_RUNTIME_DIR:-/tmp}/kbd-backlight"
case $(cat "$state" 2>/dev/null) in low) next=med ;; med) next=high ;; high) next=off ;; *) next=low ;; esac
asusctl leds set "$next" && echo "$next" >"$state"
