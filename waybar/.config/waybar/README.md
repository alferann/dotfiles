# Waybar — compatibilité Hyprland Lua

La barre est celle du paquet Arch, lancée directement par `conf/autostart.lua`
et relancée par `scripts/wallpaper-picker.sh`.

Les points des bureaux sont gérés par `hyprland/workspaces`. Le clic dépend des
commandes Lua internes de Waybar, présentes dans le paquet depuis la 0.16.0
([bug #5008](https://github.com/Alexays/Waybar/issues/5008)). Le défilement
utilise les commandes Lua explicites de `config`.

## Historique

- 15 septembre 2026 : compilation locale du commit `2a12740b`, car le paquet
  0.15.0-3 envoyait encore les anciennes commandes Hyprland.
- 17 décembre 2026 : compilation locale retirée. Elle ne démarrait plus
  (`libsndio.so.7` et `libgps.so.32` absentes) et le paquet 0.16.0-3 contient
  le correctif.
