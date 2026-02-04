#!/bin/bash
# Workspace Strip - Bande glissante circulaire de workspaces sur 3 moniteurs
# Usage: workspace-strip.sh <slide-right|slide-left|monitor-prev|monitor-next>
#
# Note: Ce systeme est concu comme solution temporaire,
# potentiellement remplacable par hyprscrolling.

STATE_FILE="/tmp/hypr-strip-state"

# Ordre des moniteurs : gauche → centre → droite
MONITORS=("HDMI-A-1" "eDP-1" "DP-2")

# Workspaces dans l'ordre circulaire
WORKSPACES=(1 2 3 4 5 6 9)
WS_COUNT=${#WORKSPACES[@]}

# Lire l'etat courant ou initialiser
read_state() {
    if [[ -f "$STATE_FILE" ]]; then
        mapfile -t STRIP < "$STATE_FILE"
    else
        # Etat initial : WS 1, 2, 3
        STRIP=(1 2 3)
        save_state
    fi
}

save_state() {
    printf '%s\n' "${STRIP[@]}" > "$STATE_FILE"
}

# Trouver l'index d'un workspace dans le tableau circulaire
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

# Obtenir le workspace suivant dans l'ordre circulaire
ws_next() {
    local idx
    idx=$(ws_index "$1")
    echo "${WORKSPACES[$(( (idx + 1) % WS_COUNT ))]}"
}

# Obtenir le workspace precedent dans l'ordre circulaire
ws_prev() {
    local idx
    idx=$(ws_index "$1")
    echo "${WORKSPACES[$(( (idx - 1 + WS_COUNT) % WS_COUNT ))]}"
}

# Appliquer la disposition : deplacer chaque workspace vers son moniteur
# Uses --batch to execute all commands atomically in a single frame,
# preventing overlapping animations between workspaces during transition.
apply_strip() {
    local batch_cmd=""
    for i in 0 1 2; do
        batch_cmd+="dispatch moveworkspacetomonitor ${STRIP[$i]} ${MONITORS[$i]} ; "
    done
    for i in 0 1 2; do
        batch_cmd+="dispatch focusmonitor ${MONITORS[$i]} ; "
        batch_cmd+="dispatch workspace ${STRIP[$i]} ; "
    done
    batch_cmd+="dispatch focusmonitor ${MONITORS[$ACTIVE_MON_IDX]}"
    hyprctl --batch "$batch_cmd" > /dev/null 2>&1
}

# Detecter l'index du moniteur actif
get_active_monitor_idx() {
    local active_mon
    active_mon=$(hyprctl activeworkspace -j 2>/dev/null | python3 -c "import json,sys; print(json.load(sys.stdin).get('monitor',''))" 2>/dev/null)
    for i in "${!MONITORS[@]}"; do
        if [[ "${MONITORS[$i]}" == "$active_mon" ]]; then
            echo "$i"
            return
        fi
    done
    echo "1"  # Par defaut : moniteur central
}

# --- Commandes ---

slide_right() {
    read_state
    ACTIVE_MON_IDX=$(get_active_monitor_idx)
    # Chaque position avance d'un workspace
    local new_strip=()
    for i in 0 1 2; do
        new_strip+=("$(ws_next "${STRIP[$i]}")")
    done
    STRIP=("${new_strip[@]}")
    save_state
    apply_strip
}

slide_left() {
    read_state
    ACTIVE_MON_IDX=$(get_active_monitor_idx)
    # Chaque position recule d'un workspace
    local new_strip=()
    for i in 0 1 2; do
        new_strip+=("$(ws_prev "${STRIP[$i]}")")
    done
    STRIP=("${new_strip[@]}")
    save_state
    apply_strip
}

monitor_prev() {
    read_state
    ACTIVE_MON_IDX=$(get_active_monitor_idx)
    # Remplacer le workspace du moniteur actif par le precedent
    STRIP[$ACTIVE_MON_IDX]=$(ws_prev "${STRIP[$ACTIVE_MON_IDX]}")
    save_state
    apply_strip
}

monitor_next() {
    read_state
    ACTIVE_MON_IDX=$(get_active_monitor_idx)
    # Remplacer le workspace du moniteur actif par le suivant
    STRIP[$ACTIVE_MON_IDX]=$(ws_next "${STRIP[$ACTIVE_MON_IDX]}")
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
