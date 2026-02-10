#!/usr/bin/env bash
set -euo pipefail

# B1 - Manual borg encrypted backup to external disk
# Backs up all Johnny Decimal directories, dotfiles, and critical configs
# Uses repokey-blake2 encryption with zstd compression

# -- Constants --
readonly LOG_FILE="/tmp/borg_backup_$(date +%Y%m%d).log"
readonly PASSPHRASE_FILE="$HOME/10-19_personnel/14_securite/.borg_passphrase"
readonly KEY_EXPORT_FILE="$HOME/10-19_personnel/14_securite/borg_key_export.txt"
readonly MOUNT_BASE="/run/media/alferann"
readonly ARCHIVE_NAME="{hostname}-{now:%Y-%m-%d_%H%M%S}"
readonly KEEP_MONTHLY=6

# -- Colors --
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly CYAN='\033[0;36m'
readonly NC='\033[0m'

# -- Return codes --
readonly RC_NO_DISK=1
readonly RC_NO_PASSPHRASE=2
readonly RC_INIT_FAILED=3
readonly RC_CREATE_FAILED=4
readonly RC_PRUNE_FAILED=5
readonly RC_COMPACT_FAILED=6
readonly RC_CHECK_FAILED=7

# -- Logging --
exec > >(tee -a "$LOG_FILE") 2>&1

log_info() {
    echo -e "${CYAN}[INFO]${NC} $(date '+%H:%M:%S') $1"
}

log_ok() {
    echo -e "${GREEN}[OK]${NC} $(date '+%H:%M:%S') $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $(date '+%H:%M:%S') $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $(date '+%H:%M:%S') $1"
}

# -- Cleanup trap: release borg lock on failure --
cleanup() {
    local exit_code=$?
    if [[ $exit_code -ne 0 ]]; then
        log_warn "Backup interrupted (exit code $exit_code), attempting to break lock..."
        borg break-lock "$BORG_REPO" 2>/dev/null || true
        notify-send -u critical "Borg Backup FAILED" \
            "Exit code: $exit_code. Check $LOG_FILE for details." 2>/dev/null || true
    fi
}
trap cleanup EXIT

# -- Step 1: Detect external disk --
log_info "Checking for mounted external disk at $MOUNT_BASE..."

if [[ ! -d "$MOUNT_BASE" ]]; then
    log_error "Mount base $MOUNT_BASE does not exist."
    exit $RC_NO_DISK
fi

external_disk=""
for mount_path in "$MOUNT_BASE"/*/; do
    if [[ -d "$mount_path" ]]; then
        external_disk="${mount_path%/}"
        break
    fi
done

if [[ -z "$external_disk" ]]; then
    log_error "No external disk found mounted at $MOUNT_BASE/*."
    notify-send -u critical "Borg Backup" \
        "No external disk detected. Please mount a disk and retry." 2>/dev/null || true
    exit $RC_NO_DISK
fi

log_ok "External disk found: $external_disk"

# -- Step 2: Set BORG_REPO and BORG_PASSPHRASE --
if [[ ! -f "$PASSPHRASE_FILE" ]]; then
    log_error "Passphrase file not found: $PASSPHRASE_FILE"
    exit $RC_NO_PASSPHRASE
fi

# Enforce secure permissions on passphrase file
file_perms=$(stat -c '%a' "$PASSPHRASE_FILE")
if [[ "$file_perms" != "600" ]]; then
    log_warn "Fixing permissions on passphrase file (was $file_perms, setting to 600)."
    chmod 600 "$PASSPHRASE_FILE"
fi

export BORG_REPO="$external_disk/borg_backup"
export BORG_PASSPHRASE
BORG_PASSPHRASE="$(cat "$PASSPHRASE_FILE")"

log_info "BORG_REPO set to $BORG_REPO"

# -- Step 3: Initialize repo if first run --
if [[ ! -d "$BORG_REPO" ]]; then
    log_info "Repository does not exist. Initializing with repokey-blake2..."
    if ! borg init --encryption=repokey-blake2 "$BORG_REPO"; then
        log_error "borg init failed."
        exit $RC_INIT_FAILED
    fi
    log_ok "Repository initialized."

    log_info "Exporting encryption key to $KEY_EXPORT_FILE..."
    borg key export "$BORG_REPO" "$KEY_EXPORT_FILE"
    chmod 600 "$KEY_EXPORT_FILE"
    log_ok "Key exported and secured (chmod 600)."
else
    log_info "Existing repository detected, skipping init."
fi

# -- Step 4: Create backup archive --
log_info "Creating backup archive: $ARCHIVE_NAME"

backup_start=$(date +%s)

if ! borg create \
    --verbose \
    --stats \
    --show-rc \
    --compression zstd,6 \
    --exclude '*.cache' \
    --exclude '*/.cache' \
    --exclude '*/telechargements/' \
    --exclude '*/node_modules' \
    --exclude '*/__pycache__' \
    --exclude '*/.venv' \
    --exclude '*/.git' \
    --exclude '*/.mozilla' \
    --exclude '*/.electron' \
    --exclude '*/Trash' \
    "$BORG_REPO::$ARCHIVE_NAME" \
    "$HOME/10-19_personnel/" \
    "$HOME/20-29_professionnel/" \
    "$HOME/30-39_finances/" \
    "$HOME/40-49_code_et_ressources/" \
    "$HOME/50-59_medias/" \
    "$HOME/60-69_immobilier/" \
    "$HOME/dotfiles/" \
    "$HOME/.ssh/" \
    "$HOME/.gnupg/" \
    "$HOME/.config/hypr/" \
    "$HOME/.config/waybar/" \
    "$HOME/.config/kitty/" \
    "$HOME/.config/mako/" \
    "$HOME/.config/wofi/" \
    "$HOME/.claude/"; then
    log_error "borg create failed."
    exit $RC_CREATE_FAILED
fi

backup_end=$(date +%s)
backup_duration=$(( backup_end - backup_start ))

log_ok "Archive created successfully in ${backup_duration}s."

# -- Step 5: Prune old archives --
log_info "Pruning archives (keeping $KEEP_MONTHLY monthly)..."

if ! borg prune \
    --verbose \
    --stats \
    --show-rc \
    --keep-monthly=$KEEP_MONTHLY \
    "$BORG_REPO"; then
    log_error "borg prune failed."
    exit $RC_PRUNE_FAILED
fi

log_ok "Prune completed."

# -- Step 6: Compact repository --
log_info "Compacting repository..."

if ! borg compact \
    --verbose \
    "$BORG_REPO"; then
    log_error "borg compact failed."
    exit $RC_COMPACT_FAILED
fi

log_ok "Compact completed."

# -- Step 7: Verify last archive --
log_info "Checking integrity of last archive..."

if ! borg check \
    --verbose \
    --show-rc \
    --last 1 \
    "$BORG_REPO"; then
    log_error "borg check failed."
    exit $RC_CHECK_FAILED
fi

log_ok "Integrity check passed."

# -- Summary --
repo_info=$(borg info "$BORG_REPO" 2>/dev/null | tail -6)

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}       BORG BACKUP COMPLETE${NC}"
echo -e "${GREEN}========================================${NC}"
echo -e "${CYAN}Disk:${NC}       $external_disk"
echo -e "${CYAN}Repository:${NC} $BORG_REPO"
echo -e "${CYAN}Duration:${NC}   ${backup_duration}s"
echo -e "${CYAN}Log:${NC}        $LOG_FILE"
echo ""
echo "$repo_info"
echo -e "${GREEN}========================================${NC}"

# -- Notification --
notify-send -u normal "Borg Backup SUCCESS" \
    "Backup completed in ${backup_duration}s. Check $LOG_FILE for details." 2>/dev/null || true

log_ok "All done. Log saved to $LOG_FILE"
