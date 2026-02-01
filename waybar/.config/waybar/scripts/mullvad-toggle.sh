#!/bin/bash
status=$(mullvad status 2>/dev/null)
if echo "$status" | grep -q "Connected"; then
    mullvad disconnect
    notify-send "Mullvad" "Disconnected" -i network-vpn-disconnected
else
    mullvad connect
    notify-send "Mullvad" "Connecting..." -i network-vpn
fi
