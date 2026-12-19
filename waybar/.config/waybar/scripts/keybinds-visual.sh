#!/usr/bin/env bash
set -euo pipefail
# Generate keybinds help from annotations in the active Lua configuration.
# Annotation format: -- @help:SECTION:Description[:Key override]

KEYBINDS_CONF="$HOME/.config/hypr/conf/keybinds.lua"

# Load pywal colors
set +u
source ~/.cache/wal/colors.sh
set -u

# Section display order
SECTION_ORDER=("APPLICATIONS" "FENETRES" "WORKSPACES" "NAVIGATION" "MEDIA" "UTILITAIRES")

# Key translation map for auto-extraction
declare -A KEY_MAP=(
    ["code:10"]="1" ["code:11"]="2" ["code:12"]="3"
    ["code:13"]="4" ["code:14"]="5" ["code:15"]="6"
    ["code:16"]="7" ["code:17"]="8" ["code:18"]="9"
    ["code:19"]="0" ["code:49"]="²"
    ["left"]="Gauche" ["right"]="Droite" ["up"]="Haut" ["down"]="Bas"
    ["Return"]="Return" ["Print"]="Print" ["space"]="Espace"
    ["comma"]="," ["period"]="." ["slash"]="/"
    ["mouse:272"]="Clic G" ["mouse:273"]="Clic D"
)

# Translate modifier string from Hyprland syntax to readable form
parse_modifiers() {
    local raw="$1" result=""
    raw="${raw//\$mainMod/SUPER}"
    for mod in $raw; do
        case "$mod" in
            SUPER) result+="SUPER + " ;;
            CTRL)  result+="Ctrl + " ;;
            ALT)   result+="Alt + " ;;
            SHIFT) result+="Shift + " ;;
        esac
    done
    echo "$result"
}

# Translate key name to readable form
translate_key() {
    local key="$1"
    key="${key#"${key%%[![:space:]]*}"}"
    key="${key%"${key##*[![:space:]]}"}"
    if [[ -n "${KEY_MAP[$key]+_}" ]]; then
        echo "${KEY_MAP[$key]}"
    else
        echo "$key"
    fi
}

# Storage: associative array section -> HTML rows
declare -A SECTION_ROWS

# Parse the quoted key combination in hl.bind calls.
bind_pattern='^hl\.bind\("([^"]+)"'
while IFS= read -r line; do
    [[ "$line" == *"-- @help:"* ]] || continue

    # Extract annotation
    annotation="${line##*-- @help:}"

    # Split on colon (max 3 fields)
    IFS=':' read -r section description key_override <<< "$annotation"

    if [[ -n "$key_override" ]]; then
        # Override mode: key combo provided manually
        key_display="$key_override"
    else
        # Auto-extract mode: parse the bind line
        bind_part="${line%%-- @help:*}"

        # Skip standalone comments (no bind statement)
        if [[ ! "$bind_part" =~ $bind_pattern ]]; then
            continue
        fi

        combination="${BASH_REMATCH[1]}"
        raw_key="${combination##* + }"
        raw_mods=""
        if [[ "$combination" == *" + "* ]]; then
            raw_mods="${combination% + *}"
            raw_mods="${raw_mods// + / }"
        fi

        mod_display="$(parse_modifiers "$raw_mods")"
        key_translated="$(translate_key "$raw_key")"
        key_display="${mod_display}${key_translated}"
    fi

    # Append row to section
    SECTION_ROWS["$section"]+="<tr><td>${key_display}</td><td>${description}</td></tr>"$'\n'
done < "$KEYBINDS_CONF"

# Build HTML sections in defined order
html_sections=""
for section_id in "${SECTION_ORDER[@]}"; do
    [[ -n "${SECTION_ROWS[$section_id]+_}" ]] || continue
    html_sections+="<div class=\"section\">"
    html_sections+="<h2>[ ${section_id} ]</h2>"
    html_sections+="<table>"
    html_sections+="${SECTION_ROWS[$section_id]}"
    html_sections+="</table>"
    html_sections+="</div>"
    html_sections+=$'\n'
done

# Display via yad
yad --text-info --html --title="Keybinds Hyprland" \
    --width=900 --height=520 \
    --button="Fermer:0" \
    <<EOF
<html>
<head>
<style>
body { background: ${background}; color: ${foreground}; font-family: sans-serif; padding: 10px; }
.container { display: flex; flex-wrap: wrap; gap: 15px; }
.section { flex: 1 1 280px; min-width: 260px; }
h2 { color: ${color5}; margin: 0 0 8px 0; font-size: 14px; border-bottom: 1px solid ${color8}; padding-bottom: 4px; }
table { width: 100%; border-collapse: collapse; }
td { padding: 4px 8px; font-size: 13px; }
td:first-child { color: ${color4}; font-weight: bold; width: 50%; }
td:last-child { color: ${color7}; }
tr:nth-child(even) { background: ${color0}; }
tr:nth-child(odd) { background: ${color8}22; }
</style>
</head>
<body>
<div class="container">
${html_sections}
</div>
</body>
</html>
EOF
