#!/usr/bin/env bash
# Toggle screen recording with wf-recorder, one process per monitor.
# First call: click each monitor to record, then Escape to start.
# Second call: stop every running recording.
set -euo pipefail

out_dir="${HYPRSHOT_DIR:-$HOME/50-59_medias/52_captures_ecran}"

if pgrep -x wf-recorder >/dev/null; then
    pkill -INT -x wf-recorder
    notify-send -a wf-recorder "Enregistrement terminé" "Fichiers dans $out_dir"
    exit 0
fi

# slurp -o: click a monitor to add it; Escape ends the selection
outputs=()
while output="$(slurp -o -f '%o')"; do
    [[ " ${outputs[*]} " == *" $output "* ]] || outputs+=("$output")
done
[[ ${#outputs[@]} -eq 0 ]] && exit 0

stamp="$(date +%F-%H%M%S)"
for output in "${outputs[@]}"; do
    # ponytail: VAAPI on the iGPU Hyprland renders on (renderD129); drop -c/-d to fall back to software x264
    wf-recorder -o "$output" -c h264_vaapi -d /dev/dri/renderD129 \
        -f "$out_dir/${stamp}_${output}.mp4" >/dev/null 2>&1 &
done
notify-send -a wf-recorder "Enregistrement en cours : ${outputs[*]}" "Super+Shift+Print pour arrêter"
