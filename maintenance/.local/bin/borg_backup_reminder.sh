#!/usr/bin/env bash
set -euo pipefail

# B2 - Monthly borg backup reminder
# Sends a critical persistent notification and adds a task to today's daily note

# -- Constants --
readonly VAULT_DAILY_DIR="$HOME/40-49_code_et_ressources/42_notes/taches/daily/archives"
readonly TODAY=$(date '+%Y-%m-%d')
readonly YEAR=$(date '+%Y')
readonly MONTH=$(date '+%m')
readonly DAILY_NOTE_DIR="$VAULT_DAILY_DIR/$YEAR/$MONTH"
readonly DAILY_NOTE_PATH="$DAILY_NOTE_DIR/$TODAY.md"
readonly BACKUP_TASK="- [ ] **BACKUP MENSUEL** : brancher disque externe et lancer borg_backup.sh"

# -- Step 1: Send critical persistent mako notification --
notify-send \
    -u critical \
    -t 0 \
    "BACKUP MENSUEL" \
    "Brancher le disque externe et lancer borg_backup.sh"

# -- Step 2: Ensure daily note directory exists --
mkdir -p "$DAILY_NOTE_DIR"

# -- Step 3: Create daily note if it does not exist --
if [[ ! -f "$DAILY_NOTE_PATH" ]]; then
    cat > "$DAILY_NOTE_PATH" << EOF
---
date: $TODAY
status: active
tags: [daily]
---

# $TODAY

## Habitudes
- [ ] Coder au moins 1h

## Taches du jour

## Taches avec deadline

## Echecs du jour

## Notes
EOF
fi

# -- Step 4: Add backup task to "Taches du jour" section --
# Check if the task is already present to avoid duplicates
if grep -qF "BACKUP MENSUEL" "$DAILY_NOTE_PATH"; then
    echo "Backup reminder task already present in $DAILY_NOTE_PATH"
    exit 0
fi

# Insert the task after the "## Taches du jour" header
# Uses a temp file for safe in-place editing
tmp_file=$(mktemp)
task_inserted=false

while IFS= read -r line; do
    echo "$line" >> "$tmp_file"
    if [[ "$line" == "## Taches du jour" ]] && [[ "$task_inserted" == false ]]; then
        echo "$BACKUP_TASK" >> "$tmp_file"
        task_inserted=true
    fi
done < "$DAILY_NOTE_PATH"

if [[ "$task_inserted" == true ]]; then
    mv "$tmp_file" "$DAILY_NOTE_PATH"
    echo "Backup reminder added to $DAILY_NOTE_PATH"
else
    rm -f "$tmp_file"
    echo "Warning: could not find '## Taches du jour' section in $DAILY_NOTE_PATH"
    # Fallback: append the task at the end
    echo "" >> "$DAILY_NOTE_PATH"
    echo "## Taches du jour" >> "$DAILY_NOTE_PATH"
    echo "$BACKUP_TASK" >> "$DAILY_NOTE_PATH"
    echo "Backup reminder appended to $DAILY_NOTE_PATH (fallback)"
fi
