#!/usr/bin/env bash
# Renvoie un JSON pour Waybar decrivant le player MPRIS actif.
# Utilise playerctl en subprocess pour eviter le binding libplayerctl
# qui fait crasher Waybar (SIGSEGV dans glibmm, v0.15.0).

set -uo pipefail

if ! playerctl status &>/dev/null; then
    jq -cn '{text:"", tooltip:"Aucun media en cours", class:"stopped"}'
    exit 0
fi

status=$(playerctl status 2>/dev/null || echo "Stopped")
artist=$(playerctl metadata artist 2>/dev/null || echo "")
title=$(playerctl metadata title 2>/dev/null || echo "")
player=$(playerctl -l 2>/dev/null | head -n1)

case "$status" in
    Playing) icon="󰎆" ;;
    Paused)  icon="󰏤" ;;
    *)       icon="󰓛" ;;
esac

if [ -n "$artist" ] && [ -n "$title" ]; then
    text="$icon $artist - $title"
elif [ -n "$title" ]; then
    text="$icon $title"
else
    text="$icon"
fi

max_len=40
if [ ${#text} -gt $max_len ]; then
    text="${text:0:$((max_len-3))}..."
fi

tooltip="${player}"$'\n'"${artist} - ${title}"

class=$(printf '%s' "$status" | tr '[:upper:]' '[:lower:]')

jq -cn \
    --arg text "$text" \
    --arg tooltip "$tooltip" \
    --arg class "$class" \
    '{text:$text, tooltip:$tooltip, class:$class}'
