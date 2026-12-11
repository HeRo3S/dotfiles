#!/usr/bin/env bash

selected=$(find ~/Projects ~/personal ~/enterprise -mindepth 1 -maxdepth 1 -type d | fzf --no-multi)
if [[ -z "$selected" ]]; then
    exit 0
fi

selected_name=$(basename "$selected" | tr ":,. " "____")

target="=$selected_name"

if ! tmux has-session -t "$target" 2>/dev/null; then
    tmux new-session -d -s "$selected_name" -c "$selected" \
        env TMUX_SESSIONIZER_READY=1 zsh -l || exit
fi

if [[ -n "$TMUX" ]]; then
    tmux switch-client -t "$target"
else
    tmux attach-session -t "$target"
fi
