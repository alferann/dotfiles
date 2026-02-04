#!/usr/bin/env bash
set -euo pipefail

# Claude Code environment cheat sheet — dynamic scan
# Scans ~/.claude/ and repo directories, displays in yad popup

CLAUDE_DIR="$HOME/.claude"
SCAN_DIRS=(
    "$HOME/dotfiles"
    "$HOME/50-59_code_et_ressources/51_depots_github"
    "$HOME/40-49_projets/41_actifs"
)

output=""

add() { output+="$1"$'\n'; }
add_section() { add ""; add "$1"; add "$(printf '%0.s-' $(seq 1 ${#1}))"; }

# ── HEADER ──
add "CLAUDE CODE — CHEAT SHEET"
add "=========================="

# ── SKILLS ──
add_section "COUCHE GLOBALE (~/.claude/)"
add ""
skills=()
for dir in "$CLAUDE_DIR"/skills/*/; do
    [ -d "$dir" ] || continue
    name=$(basename "$dir")
    desc=$(grep '^description:' "$dir/SKILL.md" 2>/dev/null | sed 's/^description: *//' | cut -c1-60)
    skills+=("$(printf "  /%-20s %s" "$name" "$desc")")
done
add "Skills (${#skills[@]})"
for s in "${skills[@]}"; do add "$s"; done

# ── PLUGINS ──
add ""
add "Plugins → Commandes"
# Extract enabled plugins from settings.json
if [ -f "$CLAUDE_DIR/settings.json" ]; then
    while IFS= read -r plugin_key; do
        plugin_name=$(echo "$plugin_key" | cut -d'@' -f1)
        plugin_dir="$CLAUDE_DIR/plugins/marketplaces/claude-plugins-official/plugins/$plugin_name"
        if [ -d "$plugin_dir" ]; then
            # Scan plugin skills for commands
            first=true
            for skill_dir in "$plugin_dir"/*/; do
                [ -d "$skill_dir" ] || continue
                skill_name=$(basename "$skill_dir")
                skill_desc=$(grep '^description:' "$skill_dir/SKILL.md" 2>/dev/null | sed 's/^description: *//' | cut -c1-45)
                if $first; then
                    add "$(printf "  %-24s %-25s %s" "$plugin_name" "/$skill_name" "$skill_desc")"
                    first=false
                else
                    add "$(printf "  %-24s %-25s %s" "" "/$skill_name" "$skill_desc")"
                fi
            done
        fi
    done < <(python3 -c "
import json, sys
with open('$CLAUDE_DIR/settings.json') as f:
    data = json.load(f)
for k, v in data.get('enabledPlugins', {}).items():
    if v: print(k)
" 2>/dev/null)
fi

# ── AGENTS ──
add ""
agents=()
for f in "$CLAUDE_DIR"/agents/*.md; do
    [ -f "$f" ] || continue
    name=$(grep '^# ' "$f" | head -1 | sed 's/^# *//')
    role=$(grep -i 'role\|description' "$f" | head -1 | sed 's/.*: *//' | cut -c1-55)
    agents+=("$(printf "  %-20s %s" "$name" "$role")")
done
add "Agents (${#agents[@]})"
for a in "${agents[@]}"; do add "$a"; done

# ── MCPs ──
add ""
mcps=()
for dir in "$CLAUDE_DIR"/plugins/marketplaces/*/external_plugins/*/; do
    [ -d "$dir" ] || continue
    name=$(basename "$dir")
    mcp_file="$dir/.mcp.json"
    [ -f "$mcp_file" ] || continue
    if grep -q '"url"' "$mcp_file" 2>/dev/null || grep -q '"http"' "$mcp_file" 2>/dev/null; then
        type="HTTP"
    else
        type="npx"
    fi
    mcps+=("$(printf "  %-14s %-10s" "$name" "$type")")
done
mcps+=("$(printf "  %-14s %-10s" "ide" "built-in")")
add "MCPs (${#mcps[@]})"
for m in "${mcps[@]}"; do add "$m"; done

# ── HOOKS ──
add ""
hooks=()
if [ -f "$CLAUDE_DIR/settings.json" ]; then
    while IFS='|' read -r event script; do
        hooks+=("$(printf "  %-16s %s" "$event" "$script")")
    done < <(python3 -c "
import json
with open('$CLAUDE_DIR/settings.json') as f:
    data = json.load(f)
seen = set()
for event, entries in data.get('hooks', {}).items():
    for entry in entries:
        for hook in entry.get('hooks', []):
            cmd = hook.get('command', '')
            script = cmd.split('/')[-1] if '/' in cmd else cmd
            key = f'{event}|{script}'
            if key not in seen:
                seen.add(key)
                print(key)
" 2>/dev/null)
fi
add "Hooks (${#hooks[@]})"
for h in "${hooks[@]}"; do add "$h"; done

# ── RULES ──
add ""
rules=()
for f in "$CLAUDE_DIR"/rules/*.md; do
    [ -f "$f" ] || continue
    name=$(basename "$f")
    heading=$(grep '^# ' "$f" | head -1 | sed 's/^# *//' | cut -c1-55)
    rules+=("$(printf "  %-20s %s" "$name" "$heading")")
done
add "Rules (${#rules[@]})"
for r in "${rules[@]}"; do add "$r"; done

# ── REPO LAYERS ──
repos_with_config=()
repos_without_config=()

scan_repo() {
    local dir="$1"
    local name
    name=$(basename "$dir")
    local has_config=false
    local details=()

    if [ -f "$dir/CLAUDE.md" ]; then
        has_config=true
        local summary
        summary=$(grep -v '^$' "$dir/CLAUDE.md" | grep -v '^#' | head -1 | cut -c1-55)
        details+=("$(printf "  %-30s %s" "CLAUDE.md" "$summary")")
    fi
    if [ -f "$dir/.claude/CLAUDE.md" ]; then
        has_config=true
        local summary
        summary=$(grep -v '^$' "$dir/.claude/CLAUDE.md" | grep -v '^#' | head -1 | cut -c1-55)
        details+=("$(printf "  %-30s %s" ".claude/CLAUDE.md" "$summary")")
    fi
    if [ -f "$dir/.claude/settings.local.json" ]; then
        has_config=true
        details+=("$(printf "  %-30s %s" ".claude/settings.local.json" "Permissions projet")")
    fi
    for cmd in "$dir"/.claude/commands/*.md; do
        [ -f "$cmd" ] || continue
        has_config=true
        local cmd_name
        cmd_name=$(basename "$cmd" .md)
        local cmd_desc
        cmd_desc=$(grep '^# ' "$cmd" | head -1 | sed 's/^# *//' | cut -c1-45)
        details+=("$(printf "  %-30s %s" ".claude/commands/$cmd_name" "$cmd_desc")")
    done
    if [ -f "$dir/.mcp.json" ]; then
        has_config=true
        details+=("$(printf "  %-30s %s" ".mcp.json" "MCPs projet")")
    fi
    # Sub-project CLAUDE.md (1 level deep, excluding .claude/)
    while IFS= read -r sub; do
        local relpath="${sub#"$dir"/}"
        local sub_summary
        sub_summary=$(grep -v '^$' "$sub" | grep -v '^#' | head -1 | cut -c1-45)
        details+=("$(printf "  %-30s %s" "$relpath" "$sub_summary")")
    done < <(find "$dir" -maxdepth 2 -name "CLAUDE.md" -not -path "*/.claude/*" -not -path "$dir/CLAUDE.md" 2>/dev/null)

    if $has_config; then
        local short_path="${dir/#$HOME/\~}"
        repos_with_config+=("REPO:$short_path")
        for d in "${details[@]}"; do
            repos_with_config+=("$d")
        done
    else
        repos_without_config+=("$name")
    fi
}

# Scan individual repos
for base in "${SCAN_DIRS[@]}"; do
    if [ -d "$base" ] && [ "$(basename "$base")" = "dotfiles" ]; then
        scan_repo "$base"
    elif [ -d "$base" ]; then
        for repo in "$base"/*/; do
            [ -d "$repo" ] || continue
            scan_repo "${repo%/}"
        done
    fi
done

# Output repo layers
for line in "${repos_with_config[@]}"; do
    if [[ "$line" == REPO:* ]]; then
        path="${line#REPO:}"
        add_section "COUCHE REPO : $path/"
    else
        add "$line"
    fi
done

if [ ${#repos_without_config[@]} -gt 0 ]; then
    add ""
    add "(Sans config Claude : $(IFS=', '; echo "${repos_without_config[*]}"))"
fi

# ── DISPLAY ──
echo "$output" | yad --text-info \
    --title="Claude Code Cheat Sheet" \
    --width=820 --height=640 \
    --fontname="JetBrains Mono 10" \
    --button="Fermer:0" \
    --no-markup \
    --center
