#!/usr/bin/env bash

CONFIG="/etc/openfortivpn/pssn.conf"
PROC_PATTERN="openfortivpn -c $CONFIG"
LOG_FILE="/tmp/pssnvpn.log"

notify_vpn() {
  local body="$1"
  local icon="$2"
  notify-send \
    -a "PSSN VPN" \
    -h boolean:transient:true \
    -h string:x-canonical-private-synchronous:pssnvpn \
    "PSSN VPN" "$body" \
    -i "$icon"
}

is_connected() {
  pgrep -f "$PROC_PATTERN" >/dev/null && ip link show ppp0 >/dev/null 2>&1
}

if [[ "$1" == "status" ]]; then
  if is_connected; then
    echo "󰖂 PSSN"
    notify_vpn "Status: Connected" "network-vpn"
  else
    echo "󰦞 PSSN"
    notify_vpn "Status: Disconnected" "network-vpn-disconnected"
  fi
  exit 0
fi

if pgrep -f "$PROC_PATTERN" >/dev/null; then
  sudo pkill -f "$PROC_PATTERN"
  notify_vpn "Disconnected" "network-vpn-disconnected"
else
  : >"$LOG_FILE"
  sudo openfortivpn -c "$CONFIG" >"$LOG_FILE" 2>&1 &
  notify_vpn "Connecting..." "network-vpn"

  # Poll up to 15 seconds for ppp0 tunnel to come up
  for _ in {1..30}; do
    if is_connected; then
      notify_vpn "Connected" "network-vpn"
      exit 0
    fi
    if ! pgrep -f "$PROC_PATTERN" >/dev/null; then
      ERR=$(tail -n 2 "$LOG_FILE" | tr '\n' ' ')
      notify_vpn "Failed: ${ERR:-Process exited}" "dialog-error"
      exit 1
    fi
    sleep 0.5
  done

  notify_vpn "Timed out waiting for tunnel (check /tmp/pssnvpn.log)" "dialog-warning"
fi
