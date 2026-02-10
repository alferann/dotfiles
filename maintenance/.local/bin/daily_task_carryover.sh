#!/usr/bin/env bash
set -euo pipefail

# B7 - Carry over uncompleted tasks from yesterday's daily note to today's
# Extracts unchecked tasks from "Taches du jour" and "Taches avec deadline"
# sections and inserts them into today's "Taches du jour" section.

vault="${HOME}/40-49_code_et_ressources/42_notes"

# Compute yesterday's and today's dates
today=$(date +%Y-%m-%d)
today_year=$(date +%Y)
today_month=$(date +%m)

yesterday=$(date -d "yesterday" +%Y-%m-%d)
yesterday_year=$(date -d "yesterday" +%Y)
yesterday_month=$(date -d "yesterday" +%m)

# Build paths for yesterday and today daily notes
yesterday_file="${vault}/taches/daily/archives/${yesterday_year}/${yesterday_month}/${yesterday}.md"
today_file="${vault}/taches/daily/archives/${today_year}/${today_month}/${today}.md"

# If yesterday's note doesn't exist, nothing to carry over
if [[ ! -f "${yesterday_file}" ]]; then
    echo "Yesterday's note does not exist: ${yesterday_file}"
    exit 0
fi

# If today's note doesn't exist, daily_note_create.sh should have run first
if [[ ! -f "${today_file}" ]]; then
    echo "Today's note does not exist: ${today_file}"
    echo "Run daily_note_create.sh first."
    exit 0
fi

# Extract unchecked tasks from a given section of a file
# Usage: extract_unchecked_tasks <file> <section_heading>
# Reads lines from the section heading until the next "## " heading,
# collecting lines that match "^- \[ \]"
extract_unchecked_tasks() {
    local file="$1"
    local section="$2"
    local in_section=false

    while IFS= read -r line; do
        if [[ "${line}" == "## ${section}" ]]; then
            in_section=true
            continue
        fi
        if [[ "${in_section}" == true ]]; then
            # Stop at the next heading
            if [[ "${line}" =~ ^##\  ]]; then
                break
            fi
            # Collect unchecked tasks
            if [[ "${line}" =~ ^-\ \[\ \] ]]; then
                echo "${line}"
            fi
        fi
    done < "${file}"
}

# Gather unchecked tasks from both sections
unchecked_tasks=()
while IFS= read -r task; do
    [[ -n "${task}" ]] && unchecked_tasks+=("${task}")
done < <(extract_unchecked_tasks "${yesterday_file}" "Taches du jour")

while IFS= read -r task; do
    [[ -n "${task}" ]] && unchecked_tasks+=("${task}")
done < <(extract_unchecked_tasks "${yesterday_file}" "Taches avec deadline")

# If no unchecked tasks, nothing to do
if [[ ${#unchecked_tasks[@]} -eq 0 ]]; then
    echo "No unchecked tasks to carry over from ${yesterday}."
    exit 0
fi

# Read today's note content
today_content=$(cat "${today_file}")

# Filter out tasks that already exist in today's note (prevent duplicates)
new_tasks=()
for task in "${unchecked_tasks[@]}"; do
    if ! grep -qF "${task}" "${today_file}"; then
        new_tasks+=("${task}")
    fi
done

if [[ ${#new_tasks[@]} -eq 0 ]]; then
    echo "All unchecked tasks already present in today's note. Nothing to carry over."
    exit 0
fi

# Build the block of new tasks to insert
task_block=""
for task in "${new_tasks[@]}"; do
    task_block+="${task}"$'\n'
done

# Insert new tasks into today's "Taches du jour" section (after the heading line)
# Use awk to insert after the "## Taches du jour" heading
awk -v tasks="${task_block}" '
    /^## Taches du jour/ {
        print
        printf "%s", tasks
        next
    }
    { print }
' "${today_file}" > "${today_file}.tmp"

mv "${today_file}.tmp" "${today_file}"

# Log what was carried over
echo "Carried over ${#new_tasks[@]} task(s) from ${yesterday} to ${today}:"
for task in "${new_tasks[@]}"; do
    echo "  ${task}"
done
