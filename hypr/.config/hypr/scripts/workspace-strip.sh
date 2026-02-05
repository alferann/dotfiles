#!/usr/bin/env bash
set -euo pipefail
# Workspace Strip - Bande glissante circulaire de workspaces
# Usage: workspace-strip.sh <slide-right|slide-left|monitor-prev|monitor-next>
#
# Detects connected monitors dynamically. Works with 1, 2, or 3 monitors.
# Note: Ce systeme est concu comme solution temporaire,
# potentiellement remplacable par hyprscrolling.

STATE_FILE="/tmp/hypr-strip-state"

# Detect connected monitors sorted left to right by X position
mapfile -t MONITORS < <(hyprctl monitors -j | jq -r 'sort_by(.x) | .[].name')
MON_COUNT=${#MONITORS[@]}

# Workspaces in circular order
WORKSPACES=(1 2 3 4 5 6)
WS_COUNT=${#WORKSPACES[@]}

# Initialize strip with one workspace per monitor
init_strip() {
    STRIP=()
    for ((i = 0; i < MON_COUNT; i++)); do
        STRIP+=("${WORKSPACES[$i]}")
    done
    save_state
}

# Read current state or initialize
read_state() {
    if [[ -f "$STATE_FILE" ]]; then
        mapfile -t STRIP < "$STATE_FILE"
        # Reinitialize if monitor count changed
        if [[ ${#STRIP[@]} -ne $MON_COUNT ]]; then
            init_strip
        fi
    else
        init_strip
    fi
}

save_state() {
    printf '%s\n' "${STRIP[@]}" > "$STATE_FILE"
}

# Find workspace index in circular array
ws_index() {
    local ws=$1
    for i in "${!WORKSPACES[@]}"; do
        if [[ "${WORKSPACES[$i]}" == "$ws" ]]; then
            echo "$i"
            return
        fi
    done
    echo "0"
}

# Get next workspace in circular order
ws_next() {
    local idx
    idx=$(ws_index "$1")
    echo "${WORKSPACES[$(( (idx + 1) % WS_COUNT ))]}"
}

# Get previous workspace in circular order
ws_prev() {
    local idx
    idx=$(ws_index "$1")
    echo "${WORKSPACES[$(( (idx - 1 + WS_COUNT) % WS_COUNT ))]}"
}

# Find next available workspace not already displayed on another monitor
find_next_available() {
    local current_ws=$1
    local direction=$2  # "next" or "prev"
    local candidate="$current_ws"
    local attempts=0

    while [[ $attempts -lt $WS_COUNT ]]; do
        if [[ "$direction" == "next" ]]; then
            candidate=$(ws_next "$candidate")
        else
            candidate=$(ws_prev "$candidate")
        fi
        attempts=$((attempts + 1))

        # Check if this workspace is already on another monitor
        local in_use=false
        for i in "${!STRIP[@]}"; do
            if [[ $i -ne $ACTIVE_MON_IDX && "${STRIP[$i]}" == "$candidate" ]]; then
                in_use=true
                break
            fi
        done

        if [[ "$in_use" == false ]]; then
            echo "$candidate"
            return
        fi
    done

    # Fallback (should not happen with WS_COUNT > MON_COUNT)
    echo "$current_ws"
}

# Apply strip layout: move each workspace to its monitor
# Uses --batch to execute all commands atomically in a single frame,
# preventing overlapping animations between workspaces during transition.
apply_strip() {
    if [[ $MON_COUNT -eq 1 ]]; then
        # Single monitor: just switch workspace directly
        hyprctl dispatch workspace "${STRIP[0]}" > /dev/null 2>&1
        return
    fi

    local batch_cmd=""
    for ((i = 0; i < MON_COUNT; i++)); do
        batch_cmd+="dispatch moveworkspacetomonitor ${STRIP[$i]} ${MONITORS[$i]} ; "
    done
    for ((i = 0; i < MON_COUNT; i++)); do
        batch_cmd+="dispatch focusmonitor ${MONITORS[$i]} ; "
        batch_cmd+="dispatch workspace ${STRIP[$i]} ; "
    done
    batch_cmd+="dispatch focusmonitor ${MONITORS[$ACTIVE_MON_IDX]}"
    hyprctl --batch "$batch_cmd" > /dev/null 2>&1
}

# Detect active monitor index
get_active_monitor_idx() {
    local active_mon
    active_mon=$(hyprctl activeworkspace -j 2>/dev/null | jq -r '.monitor // empty' 2>/dev/null)
    for i in "${!MONITORS[@]}"; do
        if [[ "${MONITORS[$i]}" == "$active_mon" ]]; then
            echo "$i"
            return
        fi
    done
    echo "0"  # Fallback: first monitor
}

# --- Commands ---

slide_right() {
    read_state
    ACTIVE_MON_IDX=$(get_active_monitor_idx)
    local new_strip=()
    for ((i = 0; i < MON_COUNT; i++)); do
        new_strip+=("$(ws_next "${STRIP[$i]}")")
    done
    STRIP=("${new_strip[@]}")
    save_state
    apply_strip
}

slide_left() {
    read_state
    ACTIVE_MON_IDX=$(get_active_monitor_idx)
    local new_strip=()
    for ((i = 0; i < MON_COUNT; i++)); do
        new_strip+=("$(ws_prev "${STRIP[$i]}")")
    done
    STRIP=("${new_strip[@]}")
    save_state
    apply_strip
}

monitor_prev() {
    read_state
    ACTIVE_MON_IDX=$(get_active_monitor_idx)
    STRIP[$ACTIVE_MON_IDX]=$(find_next_available "${STRIP[$ACTIVE_MON_IDX]}" "prev")
    save_state
    apply_strip
}

monitor_next() {
    read_state
    ACTIVE_MON_IDX=$(get_active_monitor_idx)
    STRIP[$ACTIVE_MON_IDX]=$(find_next_available "${STRIP[$ACTIVE_MON_IDX]}" "next")
    save_state
    apply_strip
}

# --- Main ---
case "$1" in
    slide-right) slide_right ;;
    slide-left)  slide_left ;;
    monitor-prev) monitor_prev ;;
    monitor-next) monitor_next ;;
    *)
        echo "Usage: $0 <slide-right|slide-left|monitor-prev|monitor-next>"
        exit 1
        ;;
esac
