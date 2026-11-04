#!/usr/bin/env bash
#
# AI assistant panes (claude / copilot) backed by per-directory tmux sessions.
# Shown either in a right-side pane or a floating popup, per global @ai_mode.
#
#   ai.sh open <claude|copilot> <path> <pane_id>   open/close in current mode
#   ai.sh toggle                                   switch side <-> floating
#
set -uo pipefail

attach() { printf 'env -u TMUX tmux attach-session -t %s' "$1"; }

show_side() { # session origin_pane
	local pane
	pane="$(tmux split-window -h -l 40% -P -F '#{pane_id}' -t "$2" "$(attach "$1")")"
	tmux set-option -p -t "$pane" @ai_session "$1"
}

show_float() { # session origin_pane
	tmux set-option -t "$1" @origin_pane "$2"
	tmux popup -w80% -h80% -xC -yC -E "$(attach "$1")"
}

cmd="${1:-}"
case "$cmd" in
open)
	kind="${2:?kind}"
	path="${3:?path}"
	origin="${4:?pane}"
	session="$(printf '%s' "${kind}-${path}" | md5sum | cut -c1-5)"

	# Called from inside the popup: close it.
	if [[ "$(tmux display-message -p '#S')" == "$session" ]]; then
		tmux detach-client
		exit 0
	fi

	# Side pane already open in this window: close it if focused, else focus it.
	while read -r id sess active; do
		[[ "$sess" == "$session" ]] || continue
		if [[ "$active" == 1 ]]; then tmux kill-pane -t "$id"; else tmux select-pane -t "$id"; fi
		exit 0
	done < <(tmux list-panes -F '#{pane_id} #{@ai_session} #{pane_active}')

	if ! tmux has-session -t "$session" 2>/dev/null; then
		tmux new-session -d -s "$session" -c "$path" "$kind"
		tmux set-option -t "$session" status off
		tmux set-option -t "$session" @ai_kind "$kind"
	fi

	if [[ "$(tmux show-option -gqv @ai_mode)" == float ]]; then
		show_float "$session" "$origin"
	else
		show_side "$session" "$origin"
	fi
	;;
toggle)
	cur_session="$(tmux display-message -p '#S')"
	side_session="$(tmux display-message -p '#{@ai_session}')"
	side_pane="$(tmux display-message -p '#{pane_id}')"

	if [[ -n "$side_session" ]]; then
		# In side pane -> float.
		tmux set-option -g @ai_mode float
		tmux kill-pane -t "$side_pane"
		show_float "$side_session" "$(tmux show-option -qv -t "$side_session" @origin_pane)"
	elif [[ -n "$(tmux display-message -p '#{@ai_kind}')" ]]; then
		# In popup -> side.
		origin="$(tmux show-option -qv -t "$cur_session" @origin_pane)"
		tmux set-option -g @ai_mode side
		tmux detach-client
		show_side "$cur_session" "$origin"
	else
		# Nothing open: just flip default.
		if [[ "$(tmux show-option -gqv @ai_mode)" == float ]]; then new=side; else new=float; fi
		tmux set-option -g @ai_mode "$new"
		tmux display-message "AI pane: $new"
	fi
	;;
kill)
	# AI side pane: kill backing session (closes pane); else plain kill-pane.
	side_session="$(tmux display-message -p '#{@ai_session}')"
	if [[ -n "$side_session" ]]; then
		tmux kill-session -t "$side_session"
	else
		tmux kill-pane
	fi
	;;
*)
	echo "Usage: $0 open <kind> <path> <pane_id> | toggle | kill" >&2
	exit 1
	;;
esac
