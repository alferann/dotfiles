#!/bin/bash
CONF="$HOME/.config/gammastep/location.conf"

# Lire les valeurs actuelles
if [ -f "$CONF" ]; then
    CUR_LAT=$(grep '^LAT=' "$CONF" | cut -d= -f2)
    CUR_LON=$(grep '^LON=' "$CONF" | cut -d= -f2)
else
    CUR_LAT=44.8378
    CUR_LON=-0.5792
fi

# Dialog zenity
RESULT=$(zenity --forms --title="Gammastep - Location" \
    --text="Coordonnees pour Gammastep :" \
    --add-entry="Latitude (actuel: $CUR_LAT)" \
    --add-entry="Longitude (actuel: $CUR_LON)" 2>/dev/null)

if [ $? -eq 0 ] && [ -n "$RESULT" ]; then
    NEW_LAT=$(echo "$RESULT" | cut -d'|' -f1)
    NEW_LON=$(echo "$RESULT" | cut -d'|' -f2)

    # Garder les valeurs actuelles si champs vides
    [ -z "$NEW_LAT" ] && NEW_LAT="$CUR_LAT"
    [ -z "$NEW_LON" ] && NEW_LON="$CUR_LON"

    # Sauvegarder
    mkdir -p "$(dirname "$CONF")"
    cat > "$CONF" << EOF
# Gammastep location (latitude:longitude)
LAT=$NEW_LAT
LON=$NEW_LON
EOF

    # Redemarrer gammastep si actif
    if pgrep -x gammastep > /dev/null; then
        pkill gammastep
        sleep 0.5
        gammastep -l "${NEW_LAT}:${NEW_LON}" &
    fi
    notify-send "Gammastep" "Location: ${NEW_LAT}, ${NEW_LON}"
fi
