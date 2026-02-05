#!/usr/bin/env bash
set -euo pipefail

# Claude Code environment cheat sheet — dynamic scan
# Scans ~/.claude/ and repo directories, displays styled HTML in yad popup

CLAUDE_DIR="$HOME/.claude"
SCAN_DIRS=(
    "$HOME/dotfiles"
    "$HOME/40-49_code_et_ressources/41_depots_github"
    "$HOME/40-49_code_et_ressources/43_archives"
)

# Load pywal colors (disable nounset: colors.sh references optional vars)
set +u
source ~/.cache/wal/colors.sh
set -u

# ── SKILLS ──
skills_rows=""
skill_count=0
for dir in "$CLAUDE_DIR"/skills/*/; do
    [ -d "$dir" ] || continue
    name=$(basename "$dir")
    desc=$(grep '^description:' "$dir/SKILL.md" 2>/dev/null | sed 's/^description: *//' | cut -c1-45 || true)
    skills_rows+="<tr><td>/$name</td><td>$desc</td></tr>"
    ((skill_count++)) || true
done

# ── PLUGINS ──
plugins_rows=""
plugin_count=0
if [ -f "$CLAUDE_DIR/settings.json" ]; then
    while IFS= read -r plugin_key; do
        plugin_name=$(echo "$plugin_key" | cut -d'@' -f1)
        plugin_dir="$CLAUDE_DIR/plugins/marketplaces/claude-plugins-official/plugins/$plugin_name"
        if [ -d "$plugin_dir" ]; then
            for skill_dir in "$plugin_dir"/*/; do
                [ -d "$skill_dir" ] || continue
                [ -f "$skill_dir/SKILL.md" ] || continue
                skill_name=$(basename "$skill_dir")
                skill_desc=$(grep '^description:' "$skill_dir/SKILL.md" 2>/dev/null | sed 's/^description: *//' | cut -c1-50 || true)
                plugins_rows+="<tr><td>$plugin_name</td><td>/$skill_name</td><td>$skill_desc</td></tr>"
                ((plugin_count++)) || true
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
agents_rows=""
agent_count=0
for f in "$CLAUDE_DIR"/agents/*.md; do
    [ -f "$f" ] || continue
    name=$(grep '^# ' "$f" | head -1 | sed 's/^# *//' || true)
    role=$(grep -i 'role\|description' "$f" | head -1 | sed 's/.*: *//' | cut -c1-35 || true)
    agents_rows+="<tr><td>$name</td><td>$role</td></tr>"
    ((agent_count++)) || true
done

# ── MCPs ──
mcps_rows=""
mcp_count=0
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
    mcps_rows+="<tr><td>$name</td><td>$type</td></tr>"
    ((mcp_count++)) || true
done
mcps_rows+="<tr><td>ide</td><td>built-in</td></tr>"
((mcp_count++)) || true

# ── HOOKS ──
hooks_rows=""
hook_count=0
if [ -f "$CLAUDE_DIR/settings.json" ]; then
    while IFS='|' read -r event script; do
        hooks_rows+="<tr><td>$event</td><td>$script</td></tr>"
        ((hook_count++)) || true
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

# ── RULES ──
rules_rows=""
rule_count=0
for f in "$CLAUDE_DIR"/rules/*.md; do
    [ -f "$f" ] || continue
    name=$(basename "$f")
    heading=$(grep '^# ' "$f" | head -1 | sed 's/^# *//' | cut -c1-55 || true)
    rules_rows+="<tr><td>$name</td><td>$heading</td></tr>"
    ((rule_count++)) || true
done

# ── REPO LAYERS ──
repos_html=""
repos_without_config=()

scan_repo() {
    local dir="$1"
    local name
    name=$(basename "$dir")
    local has_config=false
    local config_rows="" cmd_rows="" mcp_rows="" sub_rows=""
    local cmd_count=0

    # Config files (CLAUDE.md, settings)
    if [ -f "$dir/CLAUDE.md" ]; then
        has_config=true
        local summary
        summary=$(grep -v '^$' "$dir/CLAUDE.md" | grep -v '^#' | head -1 | cut -c1-55 || true)
        config_rows+="<tr><td>CLAUDE.md</td><td>$summary</td></tr>"
    fi
    if [ -f "$dir/.claude/CLAUDE.md" ]; then
        has_config=true
        local summary
        summary=$(grep -v '^$' "$dir/.claude/CLAUDE.md" | grep -v '^#' | head -1 | cut -c1-55 || true)
        config_rows+="<tr><td>.claude/CLAUDE.md</td><td>$summary</td></tr>"
    fi
    if [ -f "$dir/.claude/settings.local.json" ]; then
        has_config=true
        config_rows+="<tr><td>settings.local.json</td><td>Permissions projet</td></tr>"
    fi

    # Commands
    for cmd_file in "$dir"/.claude/commands/*.md; do
        [ -f "$cmd_file" ] || continue
        has_config=true
        local cmd_name
        cmd_name=$(basename "$cmd_file" .md)
        local cmd_desc
        cmd_desc=$(grep '^# ' "$cmd_file" | head -1 | sed 's/^# *//' | cut -c1-45 || true)
        cmd_rows+="<tr><td>/$cmd_name</td><td>$cmd_desc</td></tr>"
        ((cmd_count++)) || true
    done

    # MCPs
    if [ -f "$dir/.mcp.json" ]; then
        has_config=true
        mcp_rows+="<tr><td>.mcp.json</td><td>Configuré</td></tr>"
    fi

    # Sub-projects: full scan (CLAUDE.md, commands, MCPs, settings)
    local sub_html=""
    while IFS= read -r sub_dir; do
        local sub_name="${sub_dir#"$dir"/}"
        local sub_config="" sub_cmds="" sub_cmd_count=0 sub_has_content=false

        # Sub-project CLAUDE.md
        if [ -f "$sub_dir/CLAUDE.md" ]; then
            sub_has_content=true
            local s_summary
            s_summary=$(grep -v '^$' "$sub_dir/CLAUDE.md" | grep -v '^#' | head -1 | cut -c1-45 || true)
            sub_config+="<tr><td>CLAUDE.md</td><td>$s_summary</td></tr>"
        fi
        if [ -f "$sub_dir/.claude/CLAUDE.md" ]; then
            sub_has_content=true
            local s_summary
            s_summary=$(grep -v '^$' "$sub_dir/.claude/CLAUDE.md" | grep -v '^#' | head -1 | cut -c1-45 || true)
            sub_config+="<tr><td>.claude/CLAUDE.md</td><td>$s_summary</td></tr>"
        fi
        if [ -f "$sub_dir/.claude/settings.local.json" ]; then
            sub_has_content=true
            sub_config+="<tr><td>settings.local.json</td><td>Permissions</td></tr>"
        fi
        if [ -f "$sub_dir/.mcp.json" ]; then
            sub_has_content=true
            sub_config+="<tr><td>.mcp.json</td><td>MCPs projet</td></tr>"
        fi
        # Sub-project commands
        for s_cmd in "$sub_dir"/.claude/commands/*.md; do
            [ -f "$s_cmd" ] || continue
            sub_has_content=true
            local s_cmd_name
            s_cmd_name=$(basename "$s_cmd" .md)
            local s_cmd_desc
            s_cmd_desc=$(grep '^# ' "$s_cmd" | head -1 | sed 's/^# *//' | cut -c1-40 || true)
            sub_cmds+="<tr><td>/$s_cmd_name</td><td>$s_cmd_desc</td></tr>"
            ((sub_cmd_count++)) || true
        done

        if $sub_has_content; then
            sub_html+="<div class=\"sub-project\">"
            sub_html+="<h3>$sub_name/</h3>"
            sub_html+="<div class=\"repo-grid\">"
            if [ -n "$sub_config" ]; then
                sub_html+="<div class=\"repo-col\"><table>$sub_config</table></div>"
            fi
            if [ -n "$sub_cmds" ]; then
                sub_html+="<div class=\"repo-col\"><span class=\"sub-label\">Commands ($sub_cmd_count)</span><table>$sub_cmds</table></div>"
            fi
            sub_html+="</div></div>"
        fi
    done < <(find "$dir" -mindepth 1 -maxdepth 1 -type d -not -name ".claude" -not -name ".git" -not -name "node_modules" -not -name "__pycache__" 2>/dev/null | sort)

    if $has_config; then
        local repo_name
        repo_name=$(basename "$dir")
        repos_html+="<div class=\"section full\">"
        repos_html+="<h2>$repo_name/</h2>"
        repos_html+="<div class=\"repo-grid\">"
        # Config column
        if [ -n "$config_rows" ]; then
            repos_html+="<div class=\"repo-col\"><h3>Config</h3><table>$config_rows</table></div>"
        fi
        # Commands column
        if [ -n "$cmd_rows" ]; then
            repos_html+="<div class=\"repo-col\"><h3>Commands ($cmd_count)</h3><table>$cmd_rows</table></div>"
        fi
        # MCPs column
        if [ -n "$mcp_rows" ]; then
            repos_html+="<div class=\"repo-col\"><h3>MCPs</h3><table>$mcp_rows</table></div>"
        fi
        repos_html+="</div>"
        # Sub-projects (indented block below main repo)
        if [ -n "$sub_html" ]; then
            repos_html+="$sub_html"
        fi
        repos_html+="</div>"
    else
        repos_without_config+=("$name")
    fi
}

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

# Build optional sections
plugins_section=""
if [ "$plugin_count" -gt 0 ]; then
    plugins_section="<div class=\"section full\"><h2>Plugins ($plugin_count)</h2><table><tr class=\"header\"><th>Plugin</th><th>Commande</th><th>Description</th></tr>$plugins_rows</table></div>"
fi

no_config_line=""
if [ ${#repos_without_config[@]} -gt 0 ]; then
    no_config_line="<p class=\"dimmed\">Sans config Claude : $(IFS=', '; echo "${repos_without_config[*]}")</p>"
fi

# ── DISPLAY ──
yad --text-info --html --title="Claude Code Cheat Sheet" \
    --width=920 --height=700 \
    --button="Fermer:0" \
    --center \
    <<EOF
<html>
<head>
<style>
body {
    background: ${background};
    color: ${foreground};
    font-family: 'JetBrains Mono', 'Fira Code', monospace;
    font-size: 12px;
    padding: 12px 16px;
    margin: 0;
}
h1 {
    color: ${color5};
    font-size: 16px;
    margin: 0 0 4px 0;
    letter-spacing: 2px;
}
h1 span { color: ${color4}; font-weight: normal; font-size: 11px; letter-spacing: 0; }
hr {
    border: none;
    border-top: 1px solid ${color8};
    margin: 8px 0 12px 0;
}
.grid {
    display: flex;
    flex-wrap: wrap;
    gap: 10px;
}
.section {
    flex: 1 1 260px;
    min-width: 240px;
    margin-bottom: 6px;
}
.section.full { flex: 1 1 100%; }
.section.narrow { flex: 1 1 140px; min-width: 130px; }
.right-stack { flex: 1 1 220px; min-width: 200px; display: flex; flex-direction: column; gap: 10px; }
h2 {
    color: ${color5};
    font-size: 13px;
    margin: 0 0 6px 0;
    padding-bottom: 3px;
    border-bottom: 1px solid ${color8};
}
table {
    width: 100%;
    border-collapse: collapse;
}
th {
    text-align: left;
    color: ${color5};
    font-size: 11px;
    padding: 3px 6px;
    border-bottom: 1px solid ${color8};
}
td {
    padding: 3px 6px;
    font-size: 12px;
    vertical-align: top;
}
td:first-child {
    color: ${color4};
    font-weight: bold;
    white-space: nowrap;
}
td:last-child { color: ${color7}; }
tr:nth-child(even) { background: ${color0}; }
tr:nth-child(odd) { background: ${color8}18; }
tr.header { background: none; }
.repos-title {
    color: ${color5};
    font-size: 14px;
    margin: 12px 0 8px 0;
    padding-top: 8px;
    border-top: 1px solid ${color8};
}
.repo-grid { display: flex; flex-wrap: wrap; gap: 10px; margin-top: 4px; }
.repo-col { flex: 1 1 180px; min-width: 160px; }
h3 {
    color: ${color7};
    font-size: 11px;
    margin: 0 0 4px 0;
    font-weight: normal;
    text-transform: uppercase;
    letter-spacing: 1px;
}
.sub-project {
    margin: 6px 0 2px 16px;
    padding: 4px 0 4px 10px;
    border-left: 2px solid ${color8};
}
.sub-project h3 {
    color: ${color4};
    font-weight: bold;
    text-transform: none;
    letter-spacing: 0;
    font-size: 12px;
    margin-bottom: 4px;
}
.sub-label {
    color: ${color7};
    font-size: 10px;
    text-transform: uppercase;
    letter-spacing: 1px;
    display: block;
    margin-bottom: 2px;
}
.dimmed { color: ${color8}; font-size: 11px; font-style: italic; margin-top: 8px; }
</style>
</head>
<body>

<h1>CLAUDE CODE <span>— CHEAT SHEET</span></h1>
<hr>

<div class="grid">

<div class="section">
<h2>Skills ($skill_count)</h2>
<table>
<tr class="header"><th>Commande</th><th>Description</th></tr>
$skills_rows
</table>
</div>

<div class="section">
<h2>MCPs ($mcp_count)</h2>
<table>
<tr class="header"><th>Serveur</th><th>Type</th></tr>
$mcps_rows
</table>
</div>

<div class="right-stack">

<div class="section narrow">
<h2>Hooks ($hook_count)</h2>
<table>
<tr class="header"><th>Event</th><th>Script</th></tr>
$hooks_rows
</table>
</div>

<div class="section narrow">
<h2>Rules ($rule_count)</h2>
<table>
<tr class="header"><th>Fichier</th><th>Contenu</th></tr>
$rules_rows
</table>
</div>

<div class="section narrow">
<h2>Agents ($agent_count)</h2>
<table>
<tr class="header"><th>Nom</th><th>Role</th></tr>
$agents_rows
</table>
</div>

</div>

$plugins_section

</div>

<div class="repos-title">COUCHES REPO</div>
<div class="grid">
$repos_html
</div>
$no_config_line

</body>
</html>
EOF
