#!/usr/bin/env bash
set -euo pipefail

# B8 - Weekly backlog review reminder
# Counts unchecked tasks in the backlog file, sends a notification,
# and adds a review task to today's daily note.

vault="${HOME}/40-49_code_et_ressources/42_notes"
backlog_file="${vault}/taches/daily/backlog/backlog_import_xlsx.md"

# Compute today's date components
today=$(date +%Y-%m-%d)
year=$(date +%Y)
month=$(date +%m)

daily_dir="${vault}/taches/daily/archives/${year}/${month}"
daily_file="${daily_dir}/${today}.md"

# Count unchecked tasks in the backlog file
if [[ -f "${backlog_file}" ]]; then
    count=$(grep -cP -- '^- \[ \]' "${backlog_file}" || true)
else
    echo "Backlog file not found: ${backlog_file}"
    count=0
fi

# Send desktop notification
notify-send "Backlog Review" "${count} taches dans le backlog, prends 10 min pour en assigner a cette semaine"

# If daily note doesn't exist, create it first using the standard template
if [[ ! -f "${daily_file}" ]]; then
    mkdir -p "${daily_dir}"
    cat > "${daily_file}" << EOF
---
date: ${today}
status: active
tags: [daily]
---

# ${today}

## Habitudes
- [ ] Coder au moins 1h

## Taches du jour

## Taches avec deadline

## Echecs du jour

## Notes
EOF
    echo "Daily note created: ${daily_file}"
fi

# Task to add
review_task="- [ ] Review backlog (${count} taches en attente)"

# Prevent duplicates: check if a review backlog task already exists
if grep -qF "Review backlog" "${daily_file}"; then
    echo "Backlog review task already present in today's note. Skipping."
    exit 0
fi

# Insert the review task into "Taches du jour" section (after the heading line)
awk -v task="${review_task}" '
    /^## Taches du jour/ {
        print
        print task
        next
    }
    { print }
' "${daily_file}" > "${daily_file}.tmp"

mv "${daily_file}.tmp" "${daily_file}"

echo "Added backlog review task to ${daily_file}: ${review_task}"
