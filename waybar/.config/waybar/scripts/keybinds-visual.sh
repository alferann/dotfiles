#!/bin/bash
# Affiche les keybinds dans wofi avec detection de conflits

# Fonction pour detecter les conflits (keybinds en double)
check_conflicts() {
    grep -E "^bind" ~/.config/hypr/hyprland.conf 2>/dev/null | \
    awk -F',' '{print $1","$2}' | sort | uniq -d
}

CONFLICTS=$(check_conflicts)

# Generer le menu
{
echo "━━━━━━━ APPLICATIONS ━━━━━━━"
echo "SUPER + Return     Terminal"
echo "SUPER + D          Lanceur"
echo "SUPER + B          Brave"
echo "SUPER + E          Nautilus"
echo "SUPER + N          Obsidian"
echo "SUPER + C          VS Code"
echo "SUPER + V          VLC"
echo "SUPER + M          Monero"
echo "SUPER + K          Ce menu"
echo ""
echo "━━━━━━━ FENETRES ━━━━━━━"
echo "SUPER + Q          Fermer"
echo "SUPER + F          Plein ecran"
echo "SUPER + T          Flottant"
echo "SUPER + L          Verrouiller"
echo "SUPER + 2          Scratchpad"
echo ""
echo "━━━━━━━ WORKSPACES ━━━━━━━"
echo "SUPER + 1-6,9      Workspace"
echo "SUPER + Shift + #  Deplacer"
echo "ALT + Up/Down      Vue d'ensemble"
echo "SUPER + A          Vue d'ensemble"
echo "SUPER + , . /      Focus ecran"
echo ""
echo "━━━━━━━ NAVIGATION ━━━━━━━"
echo "SUPER + Fleches    Focus"
echo "SUPER + Shift + F  Deplacer"
echo "SUPER + Ctrl + F   Redimensionner"
echo "SUPER + Clic G     Deplacer"
echo "SUPER + Clic D     Redimensionner"
echo ""
echo "━━━━━━━ MEDIA ━━━━━━━"
echo "Print              Capture region"
echo "Shift + Print      Capture fenetre"
echo "SUPER + Print      Capture ecran"
echo "Vol +/-            Volume (OSD)"
echo "Lum +/-            Luminosite (OSD)"
echo ""
echo "━━━━━━━ UTILITAIRES ━━━━━━━"
echo "SUPER + S          Dictee vocale"
echo "SUPER + Shift + S  Arreter dictee"
echo "SUPER + Shift + C  Pipette couleur"

# Afficher les conflits s'il y en a
if [ -n "$CONFLICTS" ]; then
    echo ""
    echo "━━━━━━━ CONFLITS ━━━━━━━"
    echo "$CONFLICTS"
fi
} | wofi --dmenu \
    --prompt "Keybinds Hyprland" \
    --width 420 \
    --height 600 \
    --cache-file /dev/null
