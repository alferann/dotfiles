#!/usr/bin/env bash
set -euo pipefail

# B9 - Monthly review summary
# Iterates over all daily notes for the current month, computes statistics
# on tasks and habits, then generates a summary note and sends a notification.

vault="${HOME}/40-49_code_et_ressources/42_notes"

# Get current year and month
year=$(date +%Y)
month=$(date +%m)
today=$(date +%Y-%m-%d)

# Build path to monthly archive
monthly_dir="${vault}/taches/daily/archives/${year}/${month}"

# Check that the monthly directory exists
if [[ ! -d "${monthly_dir}" ]]; then
    echo "Monthly archive directory not found: ${monthly_dir}"
    exit 0
fi

# Initialize counters
days_with_note=0
total_tasks=0
completed_tasks=0
uncompleted_tasks=0
coding_habit_checked=0

# Iterate over all daily notes in the directory (YYYY-MM-DD.md files only)
for note_file in "${monthly_dir}"/${year}-${month}-*.md; do
    # Skip if no files match the glob
    [[ -f "${note_file}" ]] || continue

    days_with_note=$((days_with_note + 1))

    # Count total tasks (both checked and unchecked): lines starting with "- [.]"
    file_total=$(grep -c -- '^- \[.\]' "${note_file}" || true)
    total_tasks=$((total_tasks + file_total))

    # Count completed tasks: lines starting with "- [x]"
    file_completed=$(grep -c -- '^- \[x\]' "${note_file}" || true)
    completed_tasks=$((completed_tasks + file_completed))

    # Count uncompleted tasks: lines starting with "- [ ]"
    file_uncompleted=$(grep -cP -- '^- \[ \]' "${note_file}" || true)
    uncompleted_tasks=$((uncompleted_tasks + file_uncompleted))

    # Check if "Coder au moins 1h" habit is checked
    if grep -q -- '\[x\] Coder' "${note_file}"; then
        coding_habit_checked=$((coding_habit_checked + 1))
    fi
done

# Calculate completion rate
if [[ "${total_tasks}" -gt 0 ]]; then
    completion_rate=$(awk "BEGIN { printf \"%.0f\", (${completed_tasks} / ${total_tasks}) * 100 }")
else
    completion_rate=0
fi

# Calculate coding habit percentage
if [[ "${days_with_note}" -gt 0 ]]; then
    coding_percent=$(awk "BEGIN { printf \"%.0f\", (${coding_habit_checked} / ${days_with_note}) * 100 }")
else
    coding_percent=0
fi

# Get the month name in French for the heading
declare -A month_names=(
    [01]="Janvier" [02]="Fevrier" [03]="Mars" [04]="Avril"
    [05]="Mai" [06]="Juin" [07]="Juillet" [08]="Aout"
    [09]="Septembre" [10]="Octobre" [11]="Novembre" [12]="Decembre"
)
month_name="${month_names[${month}]}"

# Generate summary note
summary_file="${monthly_dir}/resume_${year}-${month}.md"

cat > "${summary_file}" << EOF
---
date: ${today}
type: resume_mensuel
tags: [recap, mensuel]
---

# Resume mensuel - ${month_name} ${year}

## Statistiques

- Jours avec daily note : ${days_with_note}
- Taches totales : ${total_tasks}
- Taches terminees : ${completed_tasks}
- Taches non terminees : ${uncompleted_tasks}
- Taux de completion : ${completion_rate}%

## Habitudes

- Coder au moins 1h : ${coding_habit_checked}/${days_with_note} jours (${coding_percent}%)

## Notes

Resume genere automatiquement le ${today}.
EOF

echo "Monthly review generated: ${summary_file}"
echo ""
echo "Summary for ${month_name} ${year}:"
echo "  Days with daily note: ${days_with_note}"
echo "  Total tasks: ${total_tasks}"
echo "  Completed: ${completed_tasks}"
echo "  Uncompleted: ${uncompleted_tasks}"
echo "  Completion rate: ${completion_rate}%"
echo "  Coding habit: ${coding_habit_checked}/${days_with_note} days (${coding_percent}%)"

# Send desktop notification with summary
notify-send "Resume mensuel - ${month_name} ${year}" \
    "Notes: ${days_with_note} | Taches: ${completed_tasks}/${total_tasks} (${completion_rate}%) | Code: ${coding_habit_checked}/${days_with_note}j"
