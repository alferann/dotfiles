#!/usr/bin/env bash
set -euo pipefail

# Sync waybar clock timezone with gammastep location.
# Reads ~/.config/gammastep/location.conf (LAT/LON), resolves the IANA
# timezone via timeapi.io (offline fallback: previous cache), patches
# the "timezone" field of waybar's clock module, then reloads waybar.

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

# Resolve IANA timezone from lat/lon via free HTTP API (no key required).
URL="https://timeapi.io/api/timezone/coordinate?latitude=${LAT}&longitude=${LON}"
RESP=$(curl -fsS --max-time 10 "$URL" 2>/dev/null || true)
TZ_NAME=$(printf '%s' "$RESP" | sed -n 's/.*"timeZone"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')

# Fallback: keep previous cached value, else UTC.
if [ -z "$TZ_NAME" ]; then
    if [ -s "$CACHE" ]; then
        TZ_NAME=$(cat "$CACHE")
        notify-send "Fuseau horaire" "API injoignable, conserve $TZ_NAME" 2>/dev/null || true
    else
        TZ_NAME="UTC"
    fi
fi

# Sanity check: IANA names contain "/" (except UTC).
if [ "$TZ_NAME" != "UTC" ] && [ -n "${TZ_NAME##*/*}" ]; then
    echo "Invalid tz returned: $TZ_NAME" >&2
    exit 1
fi

echo "$TZ_NAME" > "$CACHE"

# Sync system timezone (affects hyprlock, terminals, date(1), everything reading
# /etc/localtime). Requires NOPASSWD sudoers rule on `timedatectl set-timezone`.
CURRENT_SYS_TZ=$(timedatectl show -p Timezone --value 2>/dev/null || echo "")
if [ "$CURRENT_SYS_TZ" != "$TZ_NAME" ]; then
    if ! sudo -n timedatectl set-timezone "$TZ_NAME" 2>/dev/null; then
        notify-send "Fuseau horaire" "TZ systeme inchange ($CURRENT_SYS_TZ) — sudo requis" 2>/dev/null || true
    fi
fi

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
