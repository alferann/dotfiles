#!/bin/bash
CONF="$HOME/.config/gammastep/location.conf"

# Lire les coordonnees
if [ -f "$CONF" ]; then
    LAT=$(grep '^LAT=' "$CONF" | cut -d= -f2)
    LON=$(grep '^LON=' "$CONF" | cut -d= -f2)
else
    LAT="N/A"
    LON="N/A"
fi

if pgrep -x gammastep > /dev/null; then
    hour=$(date +%H)
    if [ "$hour" -ge 6 ] && [ "$hour" -lt 8 ]; then
        icon="󰖝"; status="Sunrise"
    elif [ "$hour" -ge 8 ] && [ "$hour" -lt 18 ]; then
        icon="󰖙"; status="Day"
    elif [ "$hour" -ge 18 ] && [ "$hour" -lt 20 ]; then
        icon="󰖛"; status="Sunset"
    else
        icon="󰖔"; status="Night"
    fi
    echo "{\"text\":\"$icon\",\"class\":\"$status\",\"tooltip\":\"Gammastep: $status\\nLocation: ${LAT}, ${LON}\"}"
else
    echo "{\"text\":\"󰖙 OFF\",\"class\":\"off\",\"tooltip\":\"Gammastep OFF\\nLocation: ${LAT}, ${LON}\"}"
fi
