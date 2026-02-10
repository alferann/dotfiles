#!/usr/bin/env bash
set -euo pipefail

# B6 - Auto daily note creation
# Creates a daily note in the Obsidian vault with a standard template
# if it does not already exist.

vault="${HOME}/40-49_code_et_ressources/42_notes"

# Compute today's date components
today=$(date +%Y-%m-%d)
year=$(date +%Y)
month=$(date +%m)

# Build the target file path
daily_dir="${vault}/taches/daily/archives/${year}/${month}"
daily_file="${daily_dir}/${today}.md"

# If the file already exists, nothing to do
if [[ -f "${daily_file}" ]]; then
    echo "Daily note already exists: ${daily_file}"
    exit 0
fi

# Create parent directories if needed
mkdir -p "${daily_dir}"

# Create the daily note with the standard template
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
