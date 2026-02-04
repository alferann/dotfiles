#!/bin/bash
WALLPAPER="$HOME/60-69_medias/61_fonds_ecran/wallpaper.jpg"
SCRIPT_DIR="$(dirname "$0")"

wallpaper=$(yad --file --title="Choose Wallpaper" --filename="$HOME/60-69_medias/61_fonds_ecran/" --file-filter="Images | *.jpg *.jpeg *.png *.webp")
if [ -n "$wallpaper" ]; then
    cp "$wallpaper" "$WALLPAPER"
    # Purge le cache pywal pour ce fichier (pywal cache par chemin, pas par contenu)
    rm -f ~/.cache/wal/schemes/*wallpaper_jpg* 2>/dev/null
    # wal genere le theme pywal (couleurs terminaux, waybar, etc.)
    wal -i "$WALLPAPER" -n
    # Nouvelle syntaxe hyprpaper (v0.8+): wallpaper '[monitor], [path], [fit_mode]'
    hyprctl hyprpaper wallpaper ", $WALLPAPER, cover"
    # Recharger waybar et mako avec les nouvelles couleurs
    sleep 1 && pkill waybar && waybar &
    pkill mako; sleep 0.3; mako &
    # Appliquer les couleurs pywal a ly (en arriere-plan pour ne pas bloquer)
    "$SCRIPT_DIR/ly-pywal.sh" &
    notify-send "Wallpaper changed" "Theme updated"
fi
