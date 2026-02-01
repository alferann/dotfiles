#!/bin/bash
if pgrep -f "nerd-dictation" > /dev/null; then
    nerd-dictation end
    notify-send "Speech-to-text" "Stopped" -i audio-input-microphone
else
    nerd-dictation begin --vosk-model-dir=~/.local/share/nerd-dictation/model-fr &
    notify-send "Speech-to-text" "Started" -i audio-input-microphone
fi
