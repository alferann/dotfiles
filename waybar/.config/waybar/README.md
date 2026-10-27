# Waybar — compatibilité Hyprland Lua

## Correctif du 15 septembre 2026

Le paquet Arch `waybar 0.15.0-3` envoie encore des commandes Hyprland anciennes
quand on clique sur les points des bureaux. L'option `on-click: activate`
ne remplace pas ce traitement interne. Le défilement, lui, utilise les
commandes Lua explicites de `config`.

Une compilation du dépôt officiel Waybar au commit
`2a12740b77ce62cf372f2ae73db1edf4ec3ad551` est installée dans
`/home/alferann/.local/lib/waybar/waybar`. Elle contient la détection du
fournisseur Lua et les commandes corrigées. Le paquet système reste installé.

`scripts/start_waybar.sh` lance cette compilation, avec repli sur
`/usr/bin/waybar` si elle est absente. Le démarrage Hyprland actif
(`conf/autostart.lua`) et le changement de fond d'écran utilisent ce lanceur.
Les rechargements par `SIGUSR2` conservent le même exécutable.

Les neuf points et leur style restent gérés par `hyprland/workspaces`.
Le clic ouvre le bureau sur l'écran auquel il est affecté, comme auparavant.

## Validation et entretien

Les trois suites de tests officielles (`waybar`, `hyprland`, `utils`) passent.
L'utilisateur a confirmé le fonctionnement du clic sur les points le
15 septembre 2026. La compilation finale conserve la prise en charge
systemd/rfkill pour les radios Wi-Fi/Bluetooth.
Le journal est dans
`/home/alferann/.cache/waybar_lua_build/meson-logs/testlog.txt`.
Le journal de la barre démarrée pour vérification est dans
`/home/alferann/.cache/waybar_lua_runtime.log`.

Cette compilation locale ne sera pas mise à jour par pacman. Une fois le
correctif livré dans le paquet Arch, faire pointer `scripts/start_waybar.sh`
vers `/usr/bin/waybar`, puis relancer la barre. En cas de bibliothèque système
incompatible avec la compilation locale, la recompiler ou revenir au paquet.

Pour reproduire la compilation à partir des sources conservées :

```bash
uv tool run --from meson==1.12.0 meson setup \
  /home/alferann/.cache/waybar_lua_build \
  /home/alferann/telechargements/waybar_lua_fix/Waybar-2a12740b77ce62cf372f2ae73db1edf4ec3ad551 \
  --buildtype=release -Dtests=enabled -Dsystemd=enabled -Drfkill=enabled \
  -Dman-pages=disabled -Dcava=disabled
ninja -C /home/alferann/.cache/waybar_lua_build -j 8
uv tool run --from meson==1.12.0 meson test \
  -C /home/alferann/.cache/waybar_lua_build --print-errorlogs
```

Ajouter `--reconfigure` à la première commande si le dossier de compilation
existe déjà. Copier le binaire construit vers un fichier provisoire dans
`~/.local/lib/waybar/`, puis le renommer en `waybar` pour remplacer atomiquement
l'exécutable ; relancer ensuite `scripts/start_waybar.sh` après arrêt de la barre.

## Sources téléchargées

- `~/telechargements/waybar_lua_fix/waybar_source.tar.gz` et son extraction :
  [archive officielle Waybar](https://codeload.github.com/Alexays/Waybar/tar.gz/2a12740b77ce62cf372f2ae73db1edf4ec3ad551).
- Meson 1.12.0, utilisé depuis le cache uv :
  [paquet Python](https://files.pythonhosted.org/packages/07/68/b0117422eb0a46d9d8d9e328f0c5b5c835179bfc058688bca35c90c89eba/meson-1.12.0-py3-none-any.whl).
- Catch2 3.7.0, dans les sous-projets des sources Waybar, pour les tests :
  [archive officielle](https://github.com/catchorg/Catch2/archive/v3.7.0.tar.gz).

Les URL et le commit sont aussi enregistrés dans
`~/telechargements/waybar_lua_fix/source.json`.

Références : [bug Waybar #5008](https://github.com/Alexays/Waybar/issues/5008),
[correctif initial](https://github.com/Alexays/Waybar/commit/05945748dccce28bf96d26d8f64a9e69a8dd49ba).
