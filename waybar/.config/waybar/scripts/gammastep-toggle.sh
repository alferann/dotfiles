#!/bin/bash
CONF="$HOME/.config/gammastep/location.conf"

# Creer le fichier config avec valeurs par defaut si absent
if [ ! -f "$CONF" ]; then
    mkdir -p "$(dirname "$CONF")"
    printf '# Gammastep location (latitude:longitude)\nLAT=44.8378\nLON=-0.5792\n' > "$CONF"
fi

# Lire les coordonnees
LAT=$(grep '^LAT=' "$CONF" | cut -d= -f2)
LON=$(grep '^LON=' "$CONF" | cut -d= -f2)

if pgrep -x gammastep > /dev/null; then
    pkill gammastep
    notify-send "Gammastep" "Desactive"
else
    gammastep -l "${LAT}:${LON}" &
    notify-send "Gammastep" "Active (${LAT}:${LON})"
fi
