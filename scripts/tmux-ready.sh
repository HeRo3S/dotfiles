#!/usr/bin/env bash

if [[ -x ./tmux-ready.sh ]]; then
    exec ./tmux-ready.sh
fi

session=$(tmux display-message -p -t "$TMUX_PANE" '#{session_id}') || exit
shell_pane=$(tmux new-window -d -P -F '#{pane_id}' -t "$session:" -c "$PWD") || exit
tmux split-window -d -v -t "$shell_pane" -c "$PWD" || exit
tmux resize-pane -t "$shell_pane" -D 10
tmux split-window -d -h -t "$shell_pane" -c "$PWD" || exit

if [[ -z "$DEVENV_ROOT" ]] && command -v fnm >/dev/null; then
    fnm use default
fi
exec nvim .
