#!/bin/bash
# Applique les couleurs pywal a ly (display manager)
# Necessite les droits sudo pour modifier /etc/ly/config.ini

WAL_COLORS="$HOME/.cache/wal/colors"
LY_CONFIG="/etc/ly/config.ini"

if [[ ! -f "$WAL_COLORS" ]]; then
    echo "Erreur: Fichier pywal non trouve ($WAL_COLORS)"
    echo "Lance d'abord: wal -i <image>"
    exit 1
fi

# Lire les couleurs pywal (format #RRGGBB)
mapfile -t colors < "$WAL_COLORS"

# Convertir #RRGGBB en 0x00RRGGBB (format ly)
hex_to_ly() {
    local color="${1#\#}"  # Enlever le #
    echo "0x00${color^^}"  # Majuscules + prefixe ly
}

# Couleurs pywal
BG=$(hex_to_ly "${colors[0]}")      # color0 - background
FG=$(hex_to_ly "${colors[7]}")      # color7 - foreground
COLOR1=$(hex_to_ly "${colors[1]}")  # color1 - accent
COLOR2=$(hex_to_ly "${colors[2]}")  # color2 - secondary
COLOR4=$(hex_to_ly "${colors[4]}")  # color4 - highlight
ERROR=$(hex_to_ly "${colors[1]}")   # color1 pour erreurs

echo "Couleurs pywal detectees:"
echo "  Background: $BG"
echo "  Foreground: $FG"
echo "  Border:     $COLOR4"
echo "  Error:      $ERROR"
echo ""

# Backup de la config actuelle
sudo cp "$LY_CONFIG" "${LY_CONFIG}.backup"
echo "Backup cree: ${LY_CONFIG}.backup"

# Appliquer les couleurs
sudo sed -i "s/^bg = .*/bg = $BG/" "$LY_CONFIG"
sudo sed -i "s/^fg = .*/fg = $FG/" "$LY_CONFIG"
sudo sed -i "s/^border_fg = .*/border_fg = $COLOR4/" "$LY_CONFIG"
sudo sed -i "s/^error_fg = .*/error_fg = $ERROR/" "$LY_CONFIG"
sudo sed -i "s/^error_bg = .*/error_bg = $BG/" "$LY_CONFIG"

# Appliquer les couleurs colormix (animation)
sudo sed -i "s/^colormix_col1 = .*/colormix_col1 = $COLOR1/" "$LY_CONFIG"
sudo sed -i "s/^colormix_col2 = .*/colormix_col2 = $COLOR2/" "$LY_CONFIG"
sudo sed -i "s/^colormix_col3 = .*/colormix_col3 = $COLOR4/" "$LY_CONFIG"

echo "Couleurs appliquees a ly!"
echo "Les changements seront visibles au prochain redemarrage."

notify-send "Ly Theme" "Couleurs pywal appliquees" 2>/dev/null
