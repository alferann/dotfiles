#!/usr/bin/env bash
set -euo pipefail

# B3 - Weekly Btrfs snapshot of @home subvolume
# This script must run as root (via systemd timer or manual sudo)
# Creates read-only snapshots with rotation (max 4 kept)

# -- Constants --
readonly LOG_FILE="/tmp/btrfs_snapshot_$(date +%Y%m%d).log"
readonly SNAPSHOT_PREFIX="@snapshots_home_"
readonly TIMESTAMP=$(date '+%Y%m%d_%H%M%S')
readonly SNAPSHOT_NAME="${SNAPSHOT_PREFIX}${TIMESTAMP}"
readonly MAX_SNAPSHOTS=4
readonly TARGET_USER="${SUDO_USER:-alferann}"
readonly MOUNT_POINT=$(mktemp -d /tmp/btrfs_toplevel.XXXXXX)

# -- Logging --
exec > >(tee -a "$LOG_FILE") 2>&1

log_info() {
    echo "[INFO] $(date '+%H:%M:%S') $1"
}

log_ok() {
    echo "[OK]   $(date '+%H:%M:%S') $1"
}

log_error() {
    echo "[ERROR] $(date '+%H:%M:%S') $1"
}

# -- Cleanup trap: always unmount and remove temp dir --
cleanup() {
    local exit_code=$?
    if mountpoint -q "$MOUNT_POINT" 2>/dev/null; then
        log_info "Unmounting $MOUNT_POINT..."
        umount "$MOUNT_POINT" 2>/dev/null || true
    fi
    rmdir "$MOUNT_POINT" 2>/dev/null || true
    if [[ $exit_code -ne 0 ]]; then
        log_error "Script failed with exit code $exit_code."
        runuser -u "$TARGET_USER" -- notify-send -u critical \
            "Btrfs Snapshot FAILED" \
            "Exit code: $exit_code. Check $LOG_FILE for details." 2>/dev/null || true
    fi
}
trap cleanup EXIT

# -- Check root privileges --
if [[ $EUID -ne 0 ]]; then
    log_error "This script must be run as root."
    exit 1
fi

# -- Step 1: Find the device containing /home and mount top-level btrfs --
log_info "Detecting btrfs device for /home..."

home_device=$(findmnt -n -o SOURCE --target /home | head -1)
# Strip subvolume path from device if present (e.g., /dev/sda2[/@home] -> /dev/sda2)
home_device=$(echo "$home_device" | sed 's/\[.*\]//')

if [[ -z "$home_device" ]]; then
    log_error "Could not determine the device for /home."
    exit 2
fi

home_fstype=$(findmnt -n -o FSTYPE --target /home | head -1)
if [[ "$home_fstype" != "btrfs" ]]; then
    log_error "/home is not on a btrfs filesystem (detected: $home_fstype)."
    exit 3
fi

log_info "Device: $home_device (btrfs)"
log_info "Mounting top-level subvolume (subvolid=5) at $MOUNT_POINT..."

if ! mount -t btrfs -o subvolid=5 "$home_device" "$MOUNT_POINT"; then
    log_error "Failed to mount top-level btrfs at $MOUNT_POINT."
    exit 4
fi

log_ok "Top-level btrfs mounted at $MOUNT_POINT"

# -- Step 2: Verify @home subvolume exists --
if [[ ! -d "$MOUNT_POINT/@home" ]]; then
    log_error "@home subvolume not found at $MOUNT_POINT/@home"
    exit 5
fi

# -- Step 3: Create read-only snapshot --
log_info "Creating read-only snapshot: $SNAPSHOT_NAME"

if ! btrfs subvolume snapshot -r "$MOUNT_POINT/@home" "$MOUNT_POINT/$SNAPSHOT_NAME"; then
    log_error "Failed to create snapshot $SNAPSHOT_NAME."
    exit 6
fi

log_ok "Snapshot created: $SNAPSHOT_NAME"

# -- Step 4: Rotate old snapshots (keep only MAX_SNAPSHOTS) --
log_info "Checking snapshot rotation (max $MAX_SNAPSHOTS)..."

# List existing snapshots sorted by name (oldest first)
mapfile -t existing_snapshots < <(
    find "$MOUNT_POINT" -maxdepth 1 -name "${SNAPSHOT_PREFIX}*" -type d | sort
)

snapshot_count=${#existing_snapshots[@]}
log_info "Found $snapshot_count snapshot(s)."

if [[ $snapshot_count -gt $MAX_SNAPSHOTS ]]; then
    remove_count=$(( snapshot_count - MAX_SNAPSHOTS ))
    log_info "Removing $remove_count oldest snapshot(s)..."

    for (( i=0; i<remove_count; i++ )); do
        old_snapshot="${existing_snapshots[$i]}"
        old_name=$(basename "$old_snapshot")
        log_info "Deleting snapshot: $old_name"
        if btrfs subvolume delete "$old_snapshot"; then
            log_ok "Deleted: $old_name"
        else
            log_error "Failed to delete: $old_name"
        fi
    done
else
    log_info "No rotation needed ($snapshot_count <= $MAX_SNAPSHOTS)."
fi

# -- Step 5: Unmount (handled by trap, but do it explicitly for logging) --
log_info "Unmounting top-level btrfs..."
umount "$MOUNT_POINT"
rmdir "$MOUNT_POINT"
log_ok "Unmounted and cleaned up."

# -- Summary --
echo ""
echo "========================================"
echo "    BTRFS SNAPSHOT COMPLETE"
echo "========================================"
echo "Device:   $home_device"
echo "Snapshot: $SNAPSHOT_NAME"
echo "Kept:     $MAX_SNAPSHOTS max"
echo "Log:      $LOG_FILE"
echo "========================================"

# -- Notify user --
runuser -u "$TARGET_USER" -- notify-send -u normal \
    "Btrfs Snapshot OK" \
    "Snapshot $SNAPSHOT_NAME created. $snapshot_count snapshot(s) total." 2>/dev/null || true

log_ok "All done. Log saved to $LOG_FILE"
