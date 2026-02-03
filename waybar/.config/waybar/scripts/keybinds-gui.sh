#!/bin/bash
keybinds=$(hyprkeys -b -r 2>/dev/null)
if [ -z "$keybinds" ]; then
    keybinds="Erreur : impossible de recuperer les keybinds.\nVerifiez que hyprkeys est installe."
fi
echo "$keybinds" | zenity --text-info \
    --title="Hyprland - Keybinds" \
    --width=800 --height=600 \
    --font="CaskaydiaCove Nerd Font Mono 11" 2>/dev/null
