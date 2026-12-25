#!/usr/bin/env bash
# Show/hide Remokon (Hyprland 0.55+, whose `hyprctl dispatch` takes a Lua dispatcher
# expression — the old `movetoworkspacesilent name,address:…` form fails with exit 7).
# Hidden = parked on the special:remokon workspace; the dock still lists the parked
# window. `--hidden` (used at login) starts the service and parks the new window.
set -u
find_win() {
    hyprctl clients -j | jq -r '.[]
        | select(.class == "io.github.bpawnzz.remokon")
        | "\(.address)\t\(.workspace.name)"' | head -1
}
park() {  # $1 = window address
    hyprctl dispatch "hl.dsp.window.move({ workspace = \"special:remokon\", window = \"address:$1\", follow = false })" >/dev/null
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
        [ -n "$win" ] && park "${win%%$'\t'*}"
    fi
    exit 0
fi
addr=${win%%$'\t'*}
ws=${win#*$'\t'}
if [ "$ws" = "special:remokon" ]; then
    hyprctl dispatch 'hl.dsp.workspace.toggle_special("remokon")' >/dev/null
else
    park "$addr"
fi
