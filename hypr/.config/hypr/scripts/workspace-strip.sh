#!/usr/bin/env bash
set -euo pipefail
# Workspace Strip - Bande glissante circulaire de workspaces
# Usage: workspace-strip.sh <slide-right|slide-left|monitor-prev|monitor-next>
#
# Detects connected monitors dynamically. Works with 1, 2, or 3 monitors.
# Note: Ce systeme est concu comme solution temporaire,
# potentiellement remplacable par hyprscrolling.

# Detect connected monitors sorted left to right by X position
mapfile -t MONITORS < <(hyprctl monitors -j | jq -r 'sort_by(.x) | .[].name')
MON_COUNT=${#MONITORS[@]}

# Workspaces in circular order
WORKSPACES=(1 2 3 4 5 6 7 8 9)
WS_COUNT=${#WORKSPACES[@]}

# Read the strip from reality: STRIP[i] = workspace currently shown on
# MONITORS[i]. Stateless by design — no /tmp file that drifts out of sync when
# workspaces are changed by other means (SUPER+N, scroll, waybar click).
read_live_strip() {
    STRIP=()
    local mons_json
    mons_json=$(hyprctl monitors -j)
    for ((i = 0; i < MON_COUNT; i++)); do
        STRIP+=("$(jq -r --arg m "${MONITORS[$i]}" \
            '.[] | select(.name==$m) | .activeWorkspace.id' <<<"$mons_json")")
    done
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

# Apply strip layout: move each workspace to its monitor, then focus the
# monitor that ends up displaying $focus_ws. Following the workspace (not a
# fixed physical monitor) keeps the active window focused even when a slide
# shifts workspaces across monitors.
# Uses one Lua evaluation to apply the layout without intermediate IPC calls.
apply_strip() {
    local focus_ws=$1

    if [[ $MON_COUNT -eq 1 ]]; then
        # Single monitor: just switch workspace directly
        hyprctl dispatch "hl.dsp.focus({ workspace = \"${STRIP[0]}\" })"
        return
    fi

    # Monitor index that will show the workspace we want focused.
    # Falls back to the leftmost monitor if $focus_ws slid off the strip.
    local focus_idx=0
    for i in "${!STRIP[@]}"; do
        if [[ "${STRIP[$i]}" == "$focus_ws" ]]; then
            focus_idx=$i
            break
        fi
    done

    local batch_cmd=""
    local monitor_lua
    for ((i = 0; i < MON_COUNT; i++)); do
        monitor_lua=$(jq -Rn --arg name "${MONITORS[$i]}" '$name')
        batch_cmd+="hl.dispatch(hl.dsp.workspace.move({ workspace = \"${STRIP[$i]}\", monitor = $monitor_lua })); "
    done
    for ((i = 0; i < MON_COUNT; i++)); do
        monitor_lua=$(jq -Rn --arg name "${MONITORS[$i]}" '$name')
        batch_cmd+="hl.dispatch(hl.dsp.focus({ monitor = $monitor_lua })); "
        batch_cmd+="hl.dispatch(hl.dsp.focus({ workspace = \"${STRIP[$i]}\" })); "
    done
    monitor_lua=$(jq -Rn --arg name "${MONITORS[$focus_idx]}" '$name')
    batch_cmd+="hl.dispatch(hl.dsp.focus({ monitor = $monitor_lua }))"
    hyprctl eval "$batch_cmd"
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

# Horizontal slide = shift the viewport over the workspace ring while keeping
# the strip's order intact (e.g. [2 4 6] -> right -> [4 6 7]): drop the far
# element, append the next/prev of the opposite end. Focus stays on the middle
# monitor so the cursor is fixed and the content scrolls underneath it.
slide_right() {
    read_live_strip
    local last_ws="${STRIP[$((MON_COUNT - 1))]}"
    STRIP=("${STRIP[@]:1}" "$(ws_next "$last_ws")")
    apply_strip "${STRIP[$((MON_COUNT / 2))]}"
}

slide_left() {
    read_live_strip
    local first_ws="${STRIP[0]}"
    STRIP=("$(ws_prev "$first_ws")" "${STRIP[@]:0:$((MON_COUNT - 1))}")
    apply_strip "${STRIP[$((MON_COUNT / 2))]}"
}

# Vertical = change only the active monitor's workspace; keep focus there.
monitor_prev() {
    read_live_strip
    ACTIVE_MON_IDX=$(get_active_monitor_idx)
    STRIP[$ACTIVE_MON_IDX]=$(find_next_available "${STRIP[$ACTIVE_MON_IDX]}" "prev")
    apply_strip "${STRIP[$ACTIVE_MON_IDX]}"
}

monitor_next() {
    read_live_strip
    ACTIVE_MON_IDX=$(get_active_monitor_idx)
    STRIP[$ACTIVE_MON_IDX]=$(find_next_available "${STRIP[$ACTIVE_MON_IDX]}" "next")
    apply_strip "${STRIP[$ACTIVE_MON_IDX]}"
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
