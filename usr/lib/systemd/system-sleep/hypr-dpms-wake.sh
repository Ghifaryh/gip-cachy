#!/usr/bin/env bash
if [ "$1" = "post" ]; then
    export HYPRLAND_INSTANCE_SIGNATURE=$(ls -1 /run/user/1000/hypr/ 2>/dev/null | head -n 1)
    export XDG_RUNTIME_DIR=/run/user/1000
    [ -n "$HYPRLAND_INSTANCE_SIGNATURE" ] && /usr/bin/hyprctl eval 'hl.dispatch(hl.dsp.dpms({ action = "on" }))' >/dev/null 2>&1
fi
