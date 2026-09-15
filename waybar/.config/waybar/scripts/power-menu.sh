#!/bin/bash
choice=$(echo -e "🔒 Lock\n⏾ Sleep\n⏻ Shutdown\n Reboot\n󰍃 Logout" | wofi --dmenu --prompt "Power" --width 250 --height 280)
case "$choice" in
    "🔒 Lock") hyprlock ;;
    "⏾ Sleep") systemctl suspend ;;
    "⏻ Shutdown") systemctl poweroff ;;
    " Reboot") systemctl reboot ;;
    "󰍃 Logout") hyprctl dispatch 'hl.dsp.exit()' ;;
esac
