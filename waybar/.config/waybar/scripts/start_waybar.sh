#!/usr/bin/env bash
set -euo pipefail

# Use the upstream Lua IPC fix until the packaged Waybar includes it.
waybar_binary="/home/alferann/.local/lib/waybar/waybar"
if [[ ! -x "$waybar_binary" ]]; then
    waybar_binary="/usr/bin/waybar"
fi
exec "$waybar_binary" "$@"
