#!/usr/bin/env bash
set -euo pipefail

# Waybar JSON status for voyage mode module

if [[ -f /tmp/hypr_voyage_mode ]]; then
    echo '{"text":"✈","class":"active","tooltip":"Mode Voyage: ON\nClic droit batterie pour desactiver"}'
else
    echo '{"text":"","class":"inactive","tooltip":""}'
fi
