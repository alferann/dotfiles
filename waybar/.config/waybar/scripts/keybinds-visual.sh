#!/bin/bash
# Affiche les keybinds dans une fenetre flottante avec tableaux par section
# Utilise les couleurs pywal

# Charger les couleurs pywal
source ~/.cache/wal/colors.sh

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

<div class="section">
<h2>[ APPLICATIONS ]</h2>
<table>
<tr><td>SUPER + Return</td><td>Terminal</td></tr>
<tr><td>SUPER + D</td><td>Lanceur</td></tr>
<tr><td>SUPER + B</td><td>Brave</td></tr>
<tr><td>SUPER + E</td><td>Nautilus</td></tr>
<tr><td>SUPER + N</td><td>Obsidian</td></tr>
<tr><td>SUPER + C</td><td>VS Code</td></tr>
<tr><td>SUPER + V</td><td>VLC</td></tr>
<tr><td>SUPER + M</td><td>Monero</td></tr>
<tr><td>SUPER + K</td><td>Ce menu</td></tr>
</table>
</div>

<div class="section">
<h2>[ FENETRES ]</h2>
<table>
<tr><td>SUPER + Q</td><td>Fermer</td></tr>
<tr><td>SUPER + F</td><td>Plein ecran</td></tr>
<tr><td>SUPER + T</td><td>Flottant</td></tr>
<tr><td>SUPER + L</td><td>Verrouiller</td></tr>
<tr><td>SUPER + ²</td><td>Scratchpad</td></tr>
</table>
</div>

<div class="section">
<h2>[ WORKSPACES ]</h2>
<table>
<tr><td>SUPER + 1-6, 9</td><td>Aller au workspace</td></tr>
<tr><td>SUPER + Shift + #</td><td>Deplacer fenetre</td></tr>
<tr><td>ALT + Up/Down</td><td>Vue d'ensemble</td></tr>
<tr><td>SUPER + A</td><td>Vue d'ensemble</td></tr>
<tr><td>SUPER + , . /</td><td>Focus ecran</td></tr>
</table>
</div>

<div class="section">
<h2>[ NAVIGATION ]</h2>
<table>
<tr><td>SUPER + Fleches</td><td>Focus fenetre</td></tr>
<tr><td>SUPER + Shift + Fl.</td><td>Deplacer fenetre</td></tr>
<tr><td>SUPER + Ctrl + Fl.</td><td>Redimensionner</td></tr>
<tr><td>SUPER + Clic G</td><td>Deplacer</td></tr>
<tr><td>SUPER + Clic D</td><td>Redimensionner</td></tr>
</table>
</div>

<div class="section">
<h2>[ MEDIA ]</h2>
<table>
<tr><td>Print</td><td>Capture region</td></tr>
<tr><td>Shift + Print</td><td>Capture fenetre</td></tr>
<tr><td>SUPER + Print</td><td>Capture ecran</td></tr>
<tr><td>Vol +/-</td><td>Volume (OSD)</td></tr>
<tr><td>Lum +/-</td><td>Luminosite (OSD)</td></tr>
</table>
</div>

<div class="section">
<h2>[ UTILITAIRES ]</h2>
<table>
<tr><td>SUPER + S</td><td>Dictee vocale</td></tr>
<tr><td>SUPER + Shift + S</td><td>Arreter dictee</td></tr>
<tr><td>SUPER + Shift + C</td><td>Pipette couleur</td></tr>
</table>
</div>

</div>
</body>
</html>
EOF
