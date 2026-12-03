#!/usr/bin/env bash
# Trigger Noctalia lockscreen only if not already locked
if [ "$(loginctl show-session "$XDG_SESSION_ID" -p LockedHint --value)" != "yes" ]; then
    loginctl lock-session
fi

# Wait 5 seconds, then turn off OLED display if still locked
sleep 5
if [ "$(loginctl show-session "$XDG_SESSION_ID" -p LockedHint --value)" = "yes" ]; then
    hyprctl eval 'hl.dispatch(hl.dsp.dpms({ action = "off" }))'
fi

# Wait another 15 seconds (20s total), then suspend if still locked
sleep 15
if [ "$(loginctl show-session "$XDG_SESSION_ID" -p LockedHint --value)" = "yes" ]; then
    systemctl suspend
    hyprctl eval 'hl.dispatch(hl.dsp.dpms({ action = "on" }))'
fi
