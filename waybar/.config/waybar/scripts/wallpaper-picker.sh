#!/bin/bash
wallpaper=$(zenity --file-selection --title="Choose Wallpaper" --file-filter="Images | *.jpg *.jpeg *.png *.webp")
if [ -n "$wallpaper" ]; then
    cp "$wallpaper" ~/Pictures/wallpaper.jpg
    wal -i ~/Pictures/wallpaper.jpg -n
    hyprctl hyprpaper wallpaper ",~/Pictures/wallpaper.jpg"
    pkill waybar && waybar &
    pkill mako && mako &
    notify-send "Wallpaper changed" "Theme updated"
fi
