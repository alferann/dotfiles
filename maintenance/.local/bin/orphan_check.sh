#!/usr/bin/env bash
set -euo pipefail

# B5 - Orphan package detection script
# Detects orphaned packages (installed as dependencies, no longer required).
# NEVER auto-removes anything -- notification and stdout only.

BOLD='\033[1m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
RESET='\033[0m'

echo -e "${BOLD}${CYAN}=== Orphan Package Detection ===${RESET}"
echo ""

# Capture orphaned packages; pacman -Qtdq returns non-zero if no orphans found
orphan_list="$(pacman -Qtdq 2>/dev/null || true)"

if [[ -z "$orphan_list" ]]; then
    echo -e "${GREEN}Aucun paquet orphelin detecte.${RESET}"

    if command -v notify-send &>/dev/null; then
        notify-send "Orphan Check" "Aucun paquet orphelin detecte." \
            --icon=dialog-information
    fi

    exit 0
fi

# Count orphaned packages
orphan_count="$(echo "$orphan_list" | wc -l)"

echo -e "${YELLOW}${orphan_count} paquet(s) orphelin(s) detecte(s) :${RESET}"
echo ""
echo "$orphan_list"
echo ""

# Build notification body (truncate to first 10 for readability)
if (( orphan_count > 10 )); then
    truncated_list="$(echo "$orphan_list" | head -n 10)"
    notification_body="${orphan_count} paquets orphelins :
${truncated_list}
... et $(( orphan_count - 10 )) autre(s)"
else
    notification_body="${orphan_count} paquet(s) orphelin(s) :
${orphan_list}"
fi

if command -v notify-send &>/dev/null; then
    notify-send "Orphan Check" "$notification_body" \
        --icon=dialog-warning
fi

# Suggest removal command (never executed automatically)
echo -e "${BOLD}${CYAN}Pour supprimer ces paquets orphelins :${RESET}"
echo -e "  ${YELLOW}sudo pacman -Rns \$(pacman -Qtdq)${RESET}"
echo ""
