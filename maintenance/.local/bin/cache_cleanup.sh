#!/usr/bin/env bash
set -euo pipefail

# B4 - Monthly cache cleanup script
# Cleans various system and user caches, logs results, and sends a notification.

log_file="/tmp/cache_cleanup_$(date +%Y%m%d).log"

# Color definitions
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

log() {
    local message="$1"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $message" | tee -a "$log_file"
}

log_colored() {
    local color="$1"
    local message="$2"
    echo -e "${color}${message}${RESET}"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $message" >> "$log_file"
}

# Get size of a directory in human-readable and bytes
get_dir_size_bytes() {
    local target="$1"
    if [[ -d "$target" ]]; then
        du -sb "$target" 2>/dev/null | awk '{print $1}' || echo 0
    else
        echo 0
    fi
}

format_bytes() {
    local bytes="$1"
    if (( bytes >= 1073741824 )); then
        awk "BEGIN {printf \"%.2f GiB\", $bytes / 1073741824}"
    elif (( bytes >= 1048576 )); then
        awk "BEGIN {printf \"%.2f MiB\", $bytes / 1048576}"
    elif (( bytes >= 1024 )); then
        awk "BEGIN {printf \"%.2f KiB\", $bytes / 1024}"
    else
        echo "${bytes} B"
    fi
}

# Track total freed space
total_freed=0

# Measure total cache size before cleanup
home_cache_before=$(get_dir_size_bytes "$HOME/.cache")
log "=== Cache cleanup started ==="
log "Home cache size before: $(format_bytes "$home_cache_before")"

echo -e "${BOLD}${CYAN}=== Monthly Cache Cleanup ===${RESET}"
echo ""

# --- 1. Pacman cache ---
log_colored "$YELLOW" "[1/6] Cleaning pacman cache (keeping last 2 versions)..."
pacman_cache_before=$(get_dir_size_bytes "/var/cache/pacman/pkg")
if sudo -n paccache -r -k 2 >> "$log_file" 2>&1; then
    pacman_cache_after=$(get_dir_size_bytes "/var/cache/pacman/pkg")
    pacman_freed=$(( pacman_cache_before - pacman_cache_after ))
    if (( pacman_freed < 0 )); then pacman_freed=0; fi
    total_freed=$(( total_freed + pacman_freed ))
    log_colored "$GREEN" "  Pacman cache: freed $(format_bytes "$pacman_freed")"
else
    log_colored "$RED" "  Pacman cache: paccache failed (sudo -n not configured?)"
fi

# --- 2. Yay cache ---
log_colored "$YELLOW" "[2/6] Cleaning yay cache..."
yay_cache_dir="$HOME/.cache/yay"
yay_freed=0
if [[ -d "$yay_cache_dir" ]]; then
    yay_before=$(get_dir_size_bytes "$yay_cache_dir")
    rm -rf "${yay_cache_dir:?}"/*
    yay_after=$(get_dir_size_bytes "$yay_cache_dir")
    yay_freed=$(( yay_before - yay_after ))
    if (( yay_freed < 0 )); then yay_freed=0; fi
    total_freed=$(( total_freed + yay_freed ))
fi
log_colored "$GREEN" "  Yay cache: freed $(format_bytes "$yay_freed")"

# --- 3. Pip cache ---
log_colored "$YELLOW" "[3/6] Cleaning pip cache..."
pip_freed=0
if command -v pip &>/dev/null; then
    pip_cache_dir="$(pip cache dir 2>/dev/null || echo "")"
    if [[ -n "$pip_cache_dir" && -d "$pip_cache_dir" ]]; then
        pip_before=$(get_dir_size_bytes "$pip_cache_dir")
        pip cache purge >> "$log_file" 2>&1 || true
        pip_after=$(get_dir_size_bytes "$pip_cache_dir")
        pip_freed=$(( pip_before - pip_after ))
        if (( pip_freed < 0 )); then pip_freed=0; fi
        total_freed=$(( total_freed + pip_freed ))
    fi
    log_colored "$GREEN" "  Pip cache: freed $(format_bytes "$pip_freed")"
else
    log_colored "$CYAN" "  Pip cache: pip not found, skipping"
fi

# --- 4. Electron/Chromium caches ---
log_colored "$YELLOW" "[4/6] Cleaning Electron/Chromium caches..."
electron_freed=0

# List of known Chromium-based cache directories
chromium_cache_paths=(
    "$HOME/.config/BraveSoftware/Brave-Browser/Default/Service Worker/CacheStorage"
    "$HOME/.config/BraveSoftware/Brave-Browser/Default/Cache"
    "$HOME/.config/BraveSoftware/Brave-Browser/Default/Code Cache"
    "$HOME/.config/google-chrome/Default/Service Worker/CacheStorage"
    "$HOME/.config/google-chrome/Default/Cache"
    "$HOME/.config/google-chrome/Default/Code Cache"
    "$HOME/.config/chromium/Default/Service Worker/CacheStorage"
    "$HOME/.config/chromium/Default/Cache"
    "$HOME/.config/chromium/Default/Code Cache"
    "$HOME/.config/Code/Cache"
    "$HOME/.config/Code/CachedData"
    "$HOME/.config/Code/CachedExtensionVSIXs"
    "$HOME/.config/discord/Cache"
    "$HOME/.config/discord/Code Cache"
    "$HOME/.config/Slack/Cache"
    "$HOME/.config/Slack/Code Cache"
    "$HOME/.config/superProductivity/Cache"
    "$HOME/.config/superProductivity/Code Cache"
    "$HOME/.config/superProductivity/GPUCache"
)

for cache_path in "${chromium_cache_paths[@]}"; do
    if [[ -d "$cache_path" ]]; then
        path_before=$(get_dir_size_bytes "$cache_path")
        rm -rf "${cache_path:?}"/*
        path_after=$(get_dir_size_bytes "$cache_path")
        path_freed=$(( path_before - path_after ))
        if (( path_freed < 0 )); then path_freed=0; fi
        electron_freed=$(( electron_freed + path_freed ))
    fi
done

total_freed=$(( total_freed + electron_freed ))
log_colored "$GREEN" "  Electron/Chromium caches: freed $(format_bytes "$electron_freed")"

# --- 5. Thumbnails ---
log_colored "$YELLOW" "[5/6] Cleaning thumbnails..."
thumbnails_dir="$HOME/.cache/thumbnails"
thumbnails_freed=0
if [[ -d "$thumbnails_dir" ]]; then
    thumb_before=$(get_dir_size_bytes "$thumbnails_dir")
    rm -rf "${thumbnails_dir:?}"/*
    thumb_after=$(get_dir_size_bytes "$thumbnails_dir")
    thumbnails_freed=$(( thumb_before - thumb_after ))
    if (( thumbnails_freed < 0 )); then thumbnails_freed=0; fi
    total_freed=$(( total_freed + thumbnails_freed ))
fi
log_colored "$GREEN" "  Thumbnails: freed $(format_bytes "$thumbnails_freed")"

# --- 6. Trash ---
log_colored "$YELLOW" "[6/6] Emptying trash..."
trash_dir="$HOME/.local/share/Trash"
trash_freed=0
if [[ -d "$trash_dir" ]]; then
    trash_before=$(get_dir_size_bytes "$trash_dir")
    rm -rf "${trash_dir:?}"/*
    trash_after=$(get_dir_size_bytes "$trash_dir")
    trash_freed=$(( trash_before - trash_after ))
    if (( trash_freed < 0 )); then trash_freed=0; fi
    total_freed=$(( total_freed + trash_freed ))
fi
log_colored "$GREEN" "  Trash: freed $(format_bytes "$trash_freed")"

# --- Final summary ---
home_cache_after=$(get_dir_size_bytes "$HOME/.cache")

echo ""
echo -e "${BOLD}${CYAN}=== Cleanup Summary ===${RESET}"
echo -e "  Pacman cache:          ${GREEN}$(format_bytes "$pacman_freed")${RESET}"
echo -e "  Yay cache:             ${GREEN}$(format_bytes "$yay_freed")${RESET}"
echo -e "  Pip cache:             ${GREEN}$(format_bytes "$pip_freed")${RESET}"
echo -e "  Electron/Chromium:     ${GREEN}$(format_bytes "$electron_freed")${RESET}"
echo -e "  Thumbnails:            ${GREEN}$(format_bytes "$thumbnails_freed")${RESET}"
echo -e "  Trash:                 ${GREEN}$(format_bytes "$trash_freed")${RESET}"
echo -e "  ${BOLD}-----------------------------${RESET}"
echo -e "  ${BOLD}Total freed:             ${GREEN}$(format_bytes "$total_freed")${RESET}"
echo ""

total_freed_formatted="$(format_bytes "$total_freed")"

log "=== Cleanup complete. Total freed: $total_freed_formatted ==="
log "Log saved to: $log_file"

echo -e "${CYAN}Log saved to: ${log_file}${RESET}"

# Send desktop notification
if command -v notify-send &>/dev/null; then
    notify-send "Cache Cleanup" "Nettoyage termine. Espace libere : $total_freed_formatted" \
        --icon=dialog-information
fi
