#!/bin/bash
WALLPAPER="$HOME/Pictures/wallpaper.jpg"
SCRIPT_DIR="$(dirname "$0")"

wallpaper=$(yad --file --title="Choose Wallpaper" --filename="$HOME/Pictures/" --file-filter="Images | *.jpg *.jpeg *.png *.webp")
if [ -n "$wallpaper" ]; then
    cp "$wallpaper" "$WALLPAPER"
    # wal genere le theme pywal (couleurs terminaux, waybar, etc.)
    wal -i "$WALLPAPER" -n -e
    # Nouvelle syntaxe hyprpaper (v0.8+): wallpaper '[monitor], [path], [fit_mode]'
    hyprctl hyprpaper wallpaper ", $WALLPAPER, cover"
    sleep 0.5 && pkill waybar && waybar &
    pkill mako; mako &
    # Appliquer les couleurs pywal a ly (demande sudo)
    "$SCRIPT_DIR/ly-pywal.sh"
    notify-send "Wallpaper changed" "Theme updated"
fi
