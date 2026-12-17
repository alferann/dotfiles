#!/bin/bash
CONF="$HOME/.config/gammastep/location.conf"

# Lire les valeurs actuelles
if [ -f "$CONF" ]; then
    CUR_LAT=$(grep '^LAT=' "$CONF" | cut -d= -f2)
    CUR_LON=$(grep '^LON=' "$CONF" | cut -d= -f2)
else
    CUR_LAT=48.8566
    CUR_LON=2.3522
fi

# Dialog zenity
RESULT=$(zenity --forms --title="Gammastep - Location" \
    --width=520 \
    --text="Coordonnees actuelles : $CUR_LAT, $CUR_LON
(laisser vide pour conserver)" \
    --add-entry="Latitude" \
    --add-entry="Longitude" 2>/dev/null)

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

    # Sync waybar clock timezone to the new location
    "$HOME/.config/waybar/scripts/sync_timezone.sh" || true
fi
