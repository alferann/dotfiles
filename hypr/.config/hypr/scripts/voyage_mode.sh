#!/usr/bin/env bash
set -euo pipefail

# Toggle battery-saving "voyage mode" for Hyprland
# Disables GPU-heavy effects and switches to power-saver profile

STATE_FILE="/tmp/hypr_voyage_mode"

activate() {
    touch "$STATE_FILE"

    # Disable visual effects in a single batch for speed
    hyprctl --batch "\
        keyword animations:enabled false; \
        keyword decoration:blur:enabled false; \
        keyword decoration:shadow:enabled false; \
        keyword decoration:dim_inactive false; \
        keyword general:rounding 0"

    # Drop eDP-1 to 60Hz
    hyprctl keyword monitor "eDP-1,2560x1600@60,0x0,1.25"

    # Switch to power-saver profile
    powerprofilesctl set power-saver

    notify-send -u low -i battery-caution "Voyage Mode" "Activated — effects disabled, 60Hz, power-saver"
}

deactivate() {
    # Remove state file BEFORE reload to prevent reapply loop
    rm -f "$STATE_FILE"

    # Reload config from disk — restores all original values
    hyprctl reload config-only

    # Restore balanced power profile
    powerprofilesctl set balanced

    notify-send -u low -i battery-full "Voyage Mode" "Deactivated — effects restored, 120Hz, balanced"
}

reapply() {
    # Called on hyprctl reload — silently re-apply if state file exists
    if [[ -f "$STATE_FILE" ]]; then
        hyprctl --batch "\
            keyword animations:enabled false; \
            keyword decoration:blur:enabled false; \
            keyword decoration:shadow:enabled false; \
            keyword decoration:dim_inactive false; \
            keyword general:rounding 0"

        hyprctl keyword monitor "eDP-1,2560x1600@60,0x0,1.25"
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
