#!/usr/bin/env bash
set -euo pipefail

if pgrep -f "vocalinux" > /dev/null; then
    pkill -f "vocalinux"
    notify-send "Speech-to-text" "Stopped" -i audio-input-microphone
else
    vocalinux --wayland &
    disown
    notify-send "Speech-to-text" "Started (Vocalinux)" -i audio-input-microphone
fi
