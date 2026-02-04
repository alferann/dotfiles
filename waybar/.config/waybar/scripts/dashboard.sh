#!/bin/bash
choice=$(echo -e "🎨 GTK Themes\n🖥️ Displays\n🔊 Audio\n📶 Network\n🔵 Bluetooth\n⚙️ Config principale\n📺 Moniteurs\n🚀 Autostart\n⌨️ Input / Trackpad\n🎨 Apparence\n📐 Layout / Plugins\n🎹 Raccourcis\n🪟 Window Rules\n📊 System Monitor\nℹ️ System Info" | wofi --dmenu --prompt "Dashboard" --width 300 --height 580)
case "$choice" in
    "🎨 GTK Themes") nwg-look ;;
    "🖥️ Displays") wdisplays ;;
    "🔊 Audio") pavucontrol ;;
    "📶 Network") nm-connection-editor ;;
    "🔵 Bluetooth") blueman-manager ;;
    "⚙️ Config principale") kitty -e micro ~/.config/hypr/hyprland.conf ;;
    "📺 Moniteurs") kitty -e micro ~/.config/hypr/conf.d/monitors.conf ;;
    "🚀 Autostart") kitty -e micro ~/.config/hypr/conf.d/autostart.conf ;;
    "⌨️ Input / Trackpad") kitty -e micro ~/.config/hypr/conf.d/input.conf ;;
    "🎨 Apparence") kitty -e micro ~/.config/hypr/conf.d/appearance.conf ;;
    "📐 Layout / Plugins") kitty -e micro ~/.config/hypr/conf.d/layout.conf ;;
    "🎹 Raccourcis") kitty -e micro ~/.config/hypr/conf.d/keybinds.conf ;;
    "🪟 Window Rules") kitty -e micro ~/.config/hypr/conf.d/windowrules.conf ;;
    "📊 System Monitor") kitty -e btop ;;
    "ℹ️ System Info") kitty -e sh -c "fastfetch && read" ;;
esac
