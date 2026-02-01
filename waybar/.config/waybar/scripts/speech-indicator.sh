#!/bin/bash
if pgrep -f "nerd-dictation" > /dev/null; then
    echo '{"text":"🎤","class":"active","tooltip":"Speech ACTIVE\\nClick to stop"}'
else
    echo '{"text":"🎙️","class":"inactive","tooltip":"Speech OFF\\nClick to start"}'
fi
