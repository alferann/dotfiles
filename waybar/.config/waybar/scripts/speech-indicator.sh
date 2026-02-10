#!/usr/bin/env bash
if pgrep -f "vocalinux" > /dev/null; then
    echo '{"text":"","class":"active","tooltip":"Vocalinux ACTIVE\\nDouble-tap Ctrl to dictate\\nClick to stop"}'
else
    echo '{"text":"","class":"inactive","tooltip":"Vocalinux OFF\\nClick to start"}'
fi
