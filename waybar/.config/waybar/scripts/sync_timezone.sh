#!/usr/bin/env bash
set -euo pipefail

# Sync waybar clock timezone with gammastep location.
# Reads ~/.config/gammastep/location.conf (LAT/LON), resolves the IANA
# timezone via python-timezonefinder, patches the "timezone" field of
# waybar's clock module, then reloads waybar (SIGUSR2).

CONF="$HOME/.config/gammastep/location.conf"
WAYBAR_CFG="$HOME/.config/waybar/config"
DOTFILES_CFG="$HOME/dotfiles/waybar/.config/waybar/config"
CACHE="$HOME/.cache/current_tz"

if [ ! -f "$CONF" ]; then
    echo "location.conf missing" >&2
    exit 1
fi

LAT=$(grep '^LAT=' "$CONF" | cut -d= -f2)
LON=$(grep '^LON=' "$CONF" | cut -d= -f2)

TZ_NAME=$(python3 - "$LAT" "$LON" <<'PY'
import sys
from timezonefinder import TimezoneFinder
tf = TimezoneFinder()
tz = tf.timezone_at(lat=float(sys.argv[1]), lng=float(sys.argv[2]))
print(tz or "UTC")
PY
)

echo "$TZ_NAME" > "$CACHE"

# Patch waybar config (live + dotfiles) — add or replace "timezone" line
# inside the "clock" block.
patch_cfg() {
    local file="$1"
    [ -f "$file" ] || return 0
    python3 - "$file" "$TZ_NAME" <<'PY'
import re, sys, pathlib
path, tz = sys.argv[1], sys.argv[2]
p = pathlib.Path(path)
text = p.read_text()
# Match "clock": { ... first field
m = re.search(r'"clock"\s*:\s*\{', text)
if not m:
    sys.exit(0)
start = m.end()
if re.search(r'"timezone"\s*:\s*"[^"]*"', text[start:start+400]):
    new = re.sub(r'"timezone"\s*:\s*"[^"]*"', f'"timezone": "{tz}"', text, count=1)
else:
    new = text[:start] + f'\n        "timezone": "{tz}",' + text[start:]
if new != text:
    p.write_text(new)
PY
}

patch_cfg "$WAYBAR_CFG"
patch_cfg "$DOTFILES_CFG"

# Reload waybar if running
if pgrep -x waybar > /dev/null; then
    pkill -SIGUSR2 waybar || true
fi

notify-send "Fuseau horaire" "$TZ_NAME (lat=$LAT lon=$LON)" 2>/dev/null || true
