# Configuration Hyprland

Migration vers Lua effectuée le 15 septembre 2026 et validée avec Hyprland
0.56.2. Le message annonçant la suppression du format `.conf` dans la version
0.57 est résolu par l'utilisation du nouveau format.

## Fichiers actifs

- `hyprland.lua` : point d'entrée et variables d'environnement.
- `conf/*.lua` : écrans, démarrage, clavier, apparence, disposition et règles.
- `conf/keybinds.lua` : 78 raccourcis, avec annotations utilisées par le menu
  d'aide Waybar (`SUPER + K`).
- `conf/colors.lua` : palette Pywal avec une palette de secours si le cache
  n'existe pas.
- `scripts/voyage_mode.sh` : mode économie d'énergie adapté à `hyprctl eval`.
- `scripts/record_toggle.sh` : enregistrement vidéo d'un ou plusieurs écrans avec
  wf-recorder (`SUPER + SHIFT + F11` ou `+ Print`, clic sur chaque écran puis Échap).

Les anciens fichiers `hyprland.conf` et `conf.d/*.conf` sont conservés comme
référence ; ils ne sont plus chargés. Les configurations de Hypridle, Hyprlock
et Hyprpaper restent au format propre à ces applications.

Le modèle Pywal `pywal/.config/wal/templates/colors_hyprland.lua` génère
`~/.cache/wal/colors_hyprland.lua`. Hyprland surveille ce module et recharge les
couleurs lorsqu'il change.

Le thème `adwaita_hyprcursor`, dans `hypr/.local/share/icons/`, est une conversion
locale du thème Adwaita installé (`adwaita-cursors 50.0-1`), réalisée avec
`hyprcursor-util 0.1.13`. Il remplace le thème Hyprcursor absent, tout en gardant
Adwaita pour les applications Xcursor. Aucun téléchargement de thème externe.

## Vérification

```bash
Hyprland --verify-config
hyprctl configerrors
hyprctl status
```

La validation a confirmé la syntaxe, les 78 combinaisons de touches, les
réglages des trois écrans, le contenu du menu d'aide et le rechargement des
couleurs après `wal -R`. Les gestes et toutes les actions des raccourcis n'ont
pas été testés manuellement. Un nouveau démarrage de session reste à vérifier.

La sauvegarde préalable et les résultats de comparaison se trouvent dans
`~/telechargements/hyprland_migration_20260915/`.

## Correctif des raccourcis du 15 septembre 2026

Les 78 combinaisons et leurs indicateurs de répétition, relâchement et
verrouillage correspondent à la sauvegarde précédant la migration. Toutefois,
`scripts/workspace-strip.sh` utilisait encore les anciens appels
`hyprctl dispatch`, rejetés avec le fournisseur de configuration Lua.
Ces appels ont été convertis, ainsi que ceux du défilement des bureaux dans
Waybar et de la déconnexion dans son menu d'alimentation.

Les quatre actions de `SUPER + ALT + flèches` ont été exécutées et leurs
bureaux résultants vérifiés sur trois écrans, avec restauration de la
disposition après chaque test. La syntaxe Bash et la configuration Hyprland
ont été validées. La réception des touches physiques et les autres actions
n'ont pas toutes été testées ; la déconnexion n'a pas été exécutée.

Référence : [configuration Lua officielle](https://wiki.hypr.land/Configuring/Start/).
