#!/usr/bin/env bash
# Toggle an idle/sleep inhibitor.
pattern='[s]ystemd-inhibit.*Caffeine active'
if pgrep -f "$pattern" >/dev/null; then
	pkill -f "$pattern"
else
	systemd-inhibit --what=idle:sleep --mode=block --why='Caffeine active' sleep infinity &
fi
qs ipc call notch caffeine >/dev/null 2>&1 || true
