#!/usr/bin/env bash
set -euo pipefail

# Detect the Framework 16 EC bug that locks the CPU at ~605 MHz (SB-RMI timeouts)
# Loads one Zen5 core for 1s, reads its real frequency and notifies once per session if stuck

# -- Constants --
readonly CORE=2
readonly THRESHOLD_MHZ=1000
readonly FLAG_FILE="${XDG_RUNTIME_DIR:-/tmp}/cpu_freq_stuck"

# -- Step 1: Load the core, then read its APERF/MPERF-based frequency --
timeout 1 taskset -c "$CORE" bash -c 'while :; do :; done' &
sleep 0.8
mhz=$(awk -v core="$CORE" '/^processor/ {p = $3} /^cpu MHz/ && p == core {printf "%d", $4}' /proc/cpuinfo)
wait || true

# -- Step 2: Notify on the first detection only --
if (( mhz >= THRESHOLD_MHZ )); then
    rm -f "$FLAG_FILE"
    exit 0
fi

echo "CPU stuck at ${mhz} MHz under load"
[[ -f "$FLAG_FILE" ]] && exit 0
touch "$FLAG_FILE"

notify-send \
    -u critical \
    -t 0 \
    "CPU bridé à ${mhz} MHz" \
    "Bug EC Framework (SB-RMI). Reset EC : éteindre, débrancher le chargeur 60 s, redémarrer."
