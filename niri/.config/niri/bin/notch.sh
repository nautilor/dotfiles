#!/usr/bin/env bash
# Toggle a quickshell notch module, starting quickshell if needed.
pgrep -f quickshell >/dev/null || { quickshell >/dev/null 2>&1 & sleep 0.5; }
quickshell ipc call notch "$1" || notify-send -i error 'Quickshell Error' "Failed to launch quickshell module $1."
