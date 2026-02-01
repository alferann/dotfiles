#!/bin/bash
if ! systemctl is-active --quiet mullvad-daemon; then
    echo '{"text":"󰌽","class":"off","tooltip":"Mullvad off"}'
    exit 0
fi
status=$(mullvad status 2>/dev/null)
if echo "$status" | grep -q "Connected"; then
    location=$(echo "$status" | grep -oP '(?<=to )[^,]+' | head -1)
    echo "{\"text\":\"󰒃 $location\",\"class\":\"connected\",\"tooltip\":\"Connected\\nClick: Disconnect\"}"
else
    echo '{"text":"󰌽","class":"disconnected","tooltip":"Disconnected\\nClick: Connect"}'
fi
