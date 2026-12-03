#!/usr/bin/env bash

AC_ONLINE=$(cat /sys/class/power_supply/AC*/online 2>/dev/null | head -n 1)

if [[ "$AC_ONLINE" == "1" ]]; then
    RATE="90"
else
    RATE="60"
fi

hyprctl eval "hl.monitor({ output = \"eDP-1\", mode = \"2880x1800@${RATE}\", position = \"0x0\", scale = 1.5 })"
