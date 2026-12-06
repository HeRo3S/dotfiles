#!/usr/bin/env bash

set -euo pipefail

monitors=$(hyprctl -j monitors all)
state=$(jq -r '.[] | select(.name == "HDMI-A-1") | .disabled' <<< "$monitors")

case "$state" in
    true)
        hyprctl eval 'hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@60", position = "1920x0", scale = 1 })'
        ;;
    false)
        if ! jq -e 'any(.[]; .name != "HDMI-A-1" and .disabled == false)' <<< "$monitors" >/dev/null; then
            printf '%s\n' 'Not disabling the only active monitor.' >&2
            exit 1
        fi
        hyprctl eval 'hl.monitor({ output = "HDMI-A-1", disabled = true })'
        ;;
    *)
        printf '%s\n' 'HDMI-A-1 is not connected.' >&2
        exit 1
        ;;
esac
