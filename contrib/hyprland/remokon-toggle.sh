#!/usr/bin/env bash
# Show/hide Remokon (Hyprland). Hidden = parked on the special:remokon workspace, where
# the window stays a mapped toplevel the dock still lists. `--hidden` (used at login)
# starts the service and parks the new window instead of showing it.
set -u
find_win() {
    hyprctl clients -j | jq -r '.[]
        | select(.class == "io.github.bpawnzz.remokon")
        | "\(.address)\t\(.workspace.name)"' | head -1
}
win=$(find_win)
if [ -z "$win" ]; then
    systemctl --user start remokon.service
    if [ "${1:-}" = "--hidden" ]; then
        for _ in $(seq 1 20); do
            win=$(find_win)
            [ -n "$win" ] && break
            sleep 0.25
        done
        [ -n "$win" ] && hyprctl dispatch movetoworkspacesilent \
            "special:remokon,address:${win%%$'\t'*}"
    fi
    exit 0
fi
addr=${win%%$'\t'*}
ws=${win#*$'\t'}
if [ "$ws" = "special:remokon" ]; then
    hyprctl dispatch togglespecialworkspace remokon
else
    hyprctl dispatch movetoworkspacesilent "special:remokon,address:$addr"
fi
