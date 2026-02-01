#!/bin/bash
choice=$(echo -e "🎨 GTK Themes\n🖥️ Displays\n🔊 Audio\n📶 Network\n🔵 Bluetooth\n⚙️ Hyprland conf\n📊 System Monitor\nℹ️ System Info" | wofi --dmenu --prompt "Dashboard" --width 300 --height 380)
case "$choice" in
    "🎨 GTK Themes") nwg-look ;;
    "🖥️ Displays") wdisplays ;;
    "🔊 Audio") pavucontrol ;;
    "📶 Network") nm-connection-editor ;;
    "🔵 Bluetooth") blueman-manager ;;
    "⚙️ Hyprland conf") kitty -e micro ~/.config/hypr/hyprland.conf ;;
    "📊 System Monitor") kitty -e btop ;;
    "ℹ️ System Info") kitty -e sh -c "fastfetch && read" ;;
esac
