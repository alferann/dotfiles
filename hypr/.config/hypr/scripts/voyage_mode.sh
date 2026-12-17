#!/usr/bin/env bash
set -euo pipefail

# Toggle battery-saving "voyage mode" for Hyprland
# Disables GPU-heavy effects and switches to power-saver profile

STATE_FILE="/tmp/hypr_voyage_mode"

apply_effects() {
    hyprctl eval 'hl.config({
        animations = { enabled = false },
        decoration = {
            blur = { enabled = false },
            shadow = { enabled = false },
            dim_inactive = false,
            rounding = 0,
        },
    }); hl.monitor({ output = "desc:BOE NE160QDM-NZ6", mode = "2560x1600@60", position = "0x0", scale = 1.25 })'
}

activate() {
    touch "$STATE_FILE"

    apply_effects

    # Switch to power-saver profile
    powerprofilesctl set power-saver

    notify-send -u low -i battery-caution "Voyage Mode" "Activated — effects disabled, 60Hz, power-saver"
}

deactivate() {
    # Remove state file BEFORE reload to prevent reapply loop
    rm -f "$STATE_FILE"

    # Reload config from disk — restores all original values
    hyprctl reload

    # Restore performance power profile
    powerprofilesctl set performance

    notify-send -u low -i battery-full "Voyage Mode" "Deactivated — effects and display settings restored, performance"
}

reapply() {
    # Called on hyprctl reload — silently re-apply if state file exists
    if [[ -f "$STATE_FILE" ]]; then
        apply_effects
        powerprofilesctl set power-saver
    fi
}

status() {
    if [[ -f "$STATE_FILE" ]]; then
        echo "on"
    else
        echo "off"
    fi
}

toggle() {
    if [[ -f "$STATE_FILE" ]]; then
        deactivate
    else
        activate
    fi
}

case "${1:-toggle}" in
    on)       activate ;;
    off)      deactivate ;;
    toggle)   toggle ;;
    status)   status ;;
    reapply)  reapply ;;
    *)        echo "Usage: $0 {on|off|toggle|status|reapply}" >&2; exit 1 ;;
esac
