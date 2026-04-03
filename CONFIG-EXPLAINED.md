# Guide complet des fichiers de configuration -- Arch Linux + Hyprland

Ce document explique chaque fichier de configuration de ce depot dotfiles.
Il est destine aux debutants qui souhaitent comprendre comment fonctionne un environnement Hyprland sur Arch Linux.

---

## Table des matieres

1. [hyprland.conf -- Configuration principale](#1-hyprlandconf)
2. [hyprlock.conf -- Ecran de verrouillage](#2-hyprlockconf)
3. [hypridle.conf -- Gestion de l'inactivite](#3-hypridleconf)
4. [hyprpaper.conf -- Fond d'ecran](#4-hyprpaperconf)
5. [Waybar config -- Barre de taches (JSON)](#5-waybar-config)
6. [Waybar style.css -- Style de la barre](#6-waybar-stylecss)
7. [kitty.conf -- Terminal](#7-kittyconf)
8. [Mako config -- Notifications](#8-mako-config)
9. [Wofi style.css -- Lanceur d'applications](#9-wofi-stylecss)
10. [starship.toml -- Invite de commande](#10-starshiptoml)
11. [GTK settings.ini -- Apparence des applications](#11-gtk-settingsini)
12. [.bashrc -- Configuration du shell](#12-bashrc)
13. [.bash_profile -- Demarrage de session](#13-bash_profile)
14. [Templates Pywal -- Couleurs dynamiques](#14-templates-pywal)
15. [install.sh -- Script d'installation](#15-installsh)
16. [Scripts de maintenance -- Backup et automatisation](#16-scripts-de-maintenance)

---

## 1. hyprland.conf

**Fichier :** `hypr/.config/hypr/hyprland.conf`

C'est le fichier racine de Hyprland, le compositeur Wayland (equivalent d'un gestionnaire de fenetres). Il definit les variables d'environnement et source 7 sous-fichiers modulaires depuis `conf.d/`.

### Architecture modulaire (conf.d/)

La configuration est decoupee en sous-fichiers pour faciliter la maintenance :

```conf
source = ~/.cache/wal/colors-hyprland.conf
source = ~/.config/hypr/conf.d/monitors.conf
source = ~/.config/hypr/conf.d/autostart.conf
source = ~/.config/hypr/conf.d/input.conf
source = ~/.config/hypr/conf.d/appearance.conf
source = ~/.config/hypr/conf.d/layout.conf
source = ~/.config/hypr/conf.d/keybinds.conf
source = ~/.config/hypr/conf.d/windowrules.conf
```

| Fichier | Contenu |
|---------|---------|
| `monitors.conf` | Configuration des 3 ecrans et assignation des workspaces |
| `autostart.conf` | Programmes lances au demarrage (waybar, mako, etc.) |
| `input.conf` | Clavier AZERTY, trackpad, gestes |
| `appearance.conf` | Bordures, blur, ombres, animations, layerrules |
| `layout.conf` | Algorithme de tiling (dwindle), gaps |
| `keybinds.conf` | Tous les raccourcis clavier |
| `windowrules.conf` | Opacite, workspaces assignes, fenetres flottantes |

### Moniteurs (monitors.conf)

```conf
monitor=eDP-1,2560x1600@120,0x0,1.25
monitor=HDMI-A-1,1920x1200@60,-1920x0,1
monitor=DP-2,1920x1200@60,2048x0,1
monitor=,preferred,auto,1
```

- `eDP-1` : ecran du laptop. `2560x1600` = resolution native, `@120` = 120 Hz, `0x0` = position (origine), `1.25` = facteur d'echelle (resolution logique ~2048x1280).
- `HDMI-A-1` : ecran externe gauche. Position `-1920x0` signifie qu'il est place a gauche de l'ecran principal.
- `DP-2` : ecran externe droit a `2048x0` (a droite, aligne avec la resolution logique du laptop).
- La derniere ligne est un **fallback** : tout ecran non reconnu utilise ses reglages preferes.

### Espaces de travail (workspaces)

```conf
workspace = 1, monitor:HDMI-A-1, default:true
workspace = 2, monitor:eDP-1, default:true
workspace = 3, monitor:DP-2, default:true
```

Les workspaces sont repartis en bande glissante circulaire sur les 3 ecrans. `default:true` signifie que c'est le workspace affiche au demarrage sur cet ecran. Il y a 6 workspaces persistants (1-6) et 1 dynamique (9). Dans Waybar, ils sont affiches comme des points (●) sans attribution nominative.

### Variables d'environnement

```conf
env = QT_QPA_PLATFORM,wayland
env = GDK_BACKEND,wayland
env = MOZ_ENABLE_WAYLAND,1
source = ~/.cache/wal/colors-hyprland.conf
```

Force les applications Qt, GTK et Firefox a utiliser Wayland. La ligne `source` importe les couleurs generees par Pywal pour les utiliser dans le reste de la config.

### Entrees (input)

```conf
input {
    kb_layout = fr
    touchpad {
        natural_scroll = true
        tap-to-click = true
        disable_while_typing = true
        clickfinger_behavior = true
    }
}
```

- `kb_layout = fr` : clavier AZERTY francais.
- `natural_scroll` : le trackpad defilecomme sur macOS/telephone (doigts vers le haut = contenu monte).
- `tap-to-click` : un tapotement = un clic.
- `clickfinger_behavior` : 2 doigts = clic droit, 3 doigts = clic milieu.

### Apparence (general + decoration)

```conf
general {
    gaps_in = 5
    gaps_out = 10
    border_size = 2
    col.active_border = $color1 $color2 45deg
    layout = dwindle
}
```

- `gaps_in` / `gaps_out` : espace en pixels entre les fenetres (interieur) et entre les fenetres et le bord de l'ecran (exterieur).
- `col.active_border` : bordure de la fenetre active avec un degrade entre 2 couleurs Pywal a 45 degres.
- `layout = dwindle` : algorithme de disposition en spirale (chaque nouvelle fenetre prend la moitie de l'espace restant).

```conf
decoration {
    rounding = 10
    blur { enabled = true; size = 8; passes = 3; }
    shadow { enabled = true; range = 30; }
    dim_inactive = true
    dim_strength = 0.1
}
```

- `rounding = 10` : coins arrondis de 10 pixels.
- `blur` : effet de flou derriere les fenetres semi-transparentes. Plus `passes` est eleve, plus le flou est prononce (mais plus gourmand en GPU).
- `dim_inactive` : les fenetres inactives sont legerement assombries (10%).

### Layerrules (flou des couches)

```conf
layerrule = blur on, match:namespace waybar
layerrule = ignore_alpha 0.3, match:namespace wofi
```

Applique l'effet de flou a Waybar, aux notifications Mako et a Wofi. `ignore_alpha` empeche les zones tres transparentes d'etre floutees (evite les artefacts).

### Animations

```conf
bezier = myBezier, 0.05, 0.9, 0.1, 1.05
animation = windows, 1, 7, myBezier
animation = workspaces, 1, 6, default
```

Definit une courbe de Bezier personnalisee pour les animations. Les fenetres s'ouvrent et se ferment avec une animation fluide de 7 unites de duree.

### Raccourcis clavier (keybinds.conf)

Les raccourcis sont definis dans `conf.d/keybinds.conf`. `$mainMod = SUPER` est declare dans le fichier racine.

| Raccourci | Action |
|---|---|
| Super + Entree | Ouvrir le terminal Kitty |
| Super + Q | Fermer la fenetre active |
| Super + D | Ouvrir le lanceur Wofi (avec icones) |
| Super + F | Plein ecran |
| Super + L | Verrouiller l'ecran |
| Super + B | Ouvrir Brave (navigateur) |
| Super + C | Ouvrir VS Code |
| Super + N | Ouvrir Obsidian |
| Super + M | Ouvrir Monero GUI |
| Super + K | Afficher les raccourcis (visuel) |
| Super + Alt + C | Claude Code Cheat Sheet |
| Super + Shift + C | Pipette couleur (hyprpicker) |
| Super + A | Overview workspaces (hyprexpo) |
| Super + Alt + ←/→ | Bande glissante workspaces (circulaire) |
| Alt + ↑/↓ | Workspace precedent/suivant sur le moniteur actif |
| Super + S | Demarrer la dictee vocale |
| Super + Shift + S | Arreter la dictee vocale |
| Super + 1-6,9 | Changer de workspace |
| Super + Shift + 1-6,9 | Deplacer fenetre vers workspace |
| Impr. ecran | Capture d'ecran (region) |
| Super + fleches | Naviguer entre les fenetres |
| Touches media | Volume, luminosite, lecture (via SwayOSD) |

`binde` (au lieu de `bind`) permet la repetition quand on maintient la touche (utile pour volume/luminosite). `bindm` est pour les actions souris.

### Scratchpad

```conf
windowrule {
    match:class = ^(scratchpad)$
    float = on
    size = 80% 60%
    workspace = special:scratch
    opacity = 0.80 0.70
}
bind = $mainMod, grave, togglespecialworkspace, scratch
```

Un **scratchpad** est un terminal flottant cache qu'on peut faire apparaitre/disparaitre avec Super + ` (touche grave). Il occupe 80% de la largeur et 60% de la hauteur, avec de la transparence.

### Regles de fenetres (window rules)

```conf
windowrule {
    match:class = ^(kitty)$
    opacity = 0.85 0.75
}
windowrule {
    match:class = ^(brave-browser)$
    opacity = 1.0 1.0
}
windowrule {
    match:class = ^(Code)$
    workspace = 1
}
```

- **Opacite** : le premier nombre est l'opacite quand la fenetre est active, le second quand elle est inactive. Kitty est a 85%/75%, les navigateurs et lecteurs video restent opaques (1.0).
- **Workspace** : certaines apps s'ouvrent automatiquement dans un workspace precis (Code dans 1, Brave dans 3, VLC dans 4, etc.).
- **Float** : certaines petites applications (pavucontrol, blueman) s'ouvrent en fenetre flottante.

---

## 2. hyprlock.conf

**Fichier :** `hypr/.config/hypr/hyprlock.conf`

Configure l'ecran de verrouillage (equivalent du lockscreen Windows/macOS).

```conf
general {
    grace = 0
    hide_cursor = true
    ignore_empty_input = true
}
```

- `grace = 0` : pas de delai de grace -- le mot de passe est demande immediatement.
- `hide_cursor` : le curseur est cache sur l'ecran de verrouillage.

```conf
background {
    path = ~/50-59_medias/51_fonds_ecran/wallpaper.jpg
    blur_passes = 3
    brightness = 0.8172
}
```

Le fond d'ecran est affiche avec un effet de flou et une luminosite reduite pour mettre en avant le champ de saisie.

```conf
input-field {
    size = 300, 60
    outer_color = rgba(89b4faff)
    inner_color = rgba(1e1e2eff)
    placeholder_text = <span foreground="##cdd6f4">Mot de passe...</span>
    fail_color = rgba(f38ba8ff)
}
```

Le champ de saisie fait 300x60 pixels, avec des couleurs Catppuccin Mocha. En cas d'erreur, la bordure devient rouge.

Les **labels** affichent l'heure en grand (150px), la date et un message de bienvenue avec le nom d'utilisateur.

---

## 3. hypridle.conf

**Fichier :** `hypr/.config/hypr/hypridle.conf`

Gere les actions declenchees par l'inactivite de l'utilisateur.

```conf
general {
    lock_cmd = pidof hyprlock || hyprlock
    before_sleep_cmd = loginctl lock-session
    after_sleep_cmd = hyprctl dispatch dpms on
}
```

- `lock_cmd` : verifie si hyprlock tourne deja (`pidof`) avant d'en lancer un autre (evite les doublons).
- `before_sleep_cmd` : verrouille la session avant la mise en veille.
- `after_sleep_cmd` : rallume les ecrans au reveil.

```conf
listener { timeout = 240; on-timeout = brightnessctl -s set 10% }
listener { timeout = 300; on-timeout = loginctl lock-session }
listener { timeout = 600; on-timeout = hyprctl dispatch dpms off }
```

Trois paliers d'inactivite :

| Delai | Action |
|---|---|
| 4 min (240s) | Luminosite baissee a 10% (restauree au mouvement) |
| 5 min (300s) | Ecran verrouille |
| 10 min (600s) | Ecrans eteints (DPMS off) |

---

## 4. hyprpaper.conf

**Fichier :** `hypr/.config/hypr/hyprpaper.conf`

```conf
wallpaper {
    monitor =
    path = ~/50-59_medias/51_fonds_ecran/wallpaper.jpg
    fit_mode = cover
}
splash = false
ipc = on
```

Nouvelle syntaxe hyprpaper (v0.8+) : le bloc `wallpaper {}` remplace les anciennes directives `preload` et `wallpaper =`.

- `monitor =` (vide) : applique le wallpaper a tous les ecrans.
- `path` : chemin vers l'image (architecture Johnny Decimal).
- `fit_mode = cover` : l'image remplit l'ecran en conservant le ratio.
- `ipc = on` : permet a d'autres programmes de changer le fond d'ecran dynamiquement.

---

## 5. Waybar config

**Fichier :** `waybar/.config/waybar/config`

Waybar est la barre de taches en haut de l'ecran. La config est en JSON.

```json
{
    "layer": "top",
    "position": "top",
    "output": "eDP-1",
    "height": 38,
    "margin-top": 8,
    "margin-left": 10,
    "margin-right": 10
}
```

- `layer: top` : la barre reste au-dessus des fenetres.
- `output: eDP-1` : affichee uniquement sur l'ecran du laptop.
- Les marges creent un effet "flottant" (la barre ne touche pas les bords).

### Disposition des modules (ilots groupes)

Les modules sont organises en **ilots groupes** (visuellement colles avec des separateurs internes) :

```json
"modules-left": ["custom/arch-menu", "custom/claude-code", "mpris"],
"modules-center": ["group/center"],
"modules-right": ["memory", "group/connectivity", "battery", "group/tools", "group/system"]
```

Les groupes regroupent plusieurs modules dans un meme ilot visuel :

| Groupe | Modules | Description |
|--------|---------|-------------|
| `group/center` | clock, hyprland/workspaces | Heure + workspaces au centre |
| `group/connectivity` | custom/mullvad, network, custom/gammastep | Reseau et filtres |
| `group/tools` | custom/dashboard, custom/theme | Outils et parametres |
| `group/system` | custom/speech-indicator, tray | Indicateurs systeme |

### Modules importants

- **clock** : heure au format HH:MM, avec format alternatif au clic (date complete). Tooltip avec calendrier.
- **workspaces** : affiche les workspaces comme des points (●). 6 persistants (1-6). Le workspace actif a un degrade colore. Le scroll de la souris permet de naviguer entre eux.
- **custom/claude-code** : logo Claude Code (favicon) affiche via CSS `background-image`. Clic pour ouvrir la cheat sheet Claude Code. Raccourci : SUPER+ALT+C.
- **mpris** : affiche l'artiste et le titre en cours de lecture. Clic pour play/pause, clic droit pour piste suivante.
- **memory** : utilisation RAM en pourcentage. Clic pour ouvrir btop.
- **battery** : niveau de batterie avec icones differentes selon le niveau, et animation clignotante en dessous de 30%.
- **network** : affiche le SSID WiFi avec des icones de force de signal.
- **custom/mullvad** : statut du VPN Mullvad (JSON), clic pour activer/desactiver.
- **custom/gammastep** : filtre lumiere bleue avec couleurs fixes selon la periode (jour/nuit/lever/coucher).
- **custom/speech-indicator** : indicateur de dictee vocale active/inactive avec animation pulsation.
- **tray** : icones systeme (comme la zone de notification Windows).

---

## 6. Waybar style.css

**Fichier :** `waybar/.config/waybar/style.css`

```css
@import "colors-waybar.css";

window#waybar {
    background-color: transparent;
}
```

Le fond de la barre est transparent -- ce sont les modules individuels qui ont leur propre fond. Les couleurs sont importees depuis le fichier genere par Pywal (`@color0` a `@color15`).

### Design en ilots

```css
#clock {
    border-radius: 12px 0 0 12px;
    border-right: none;
}
#workspaces {
    border-radius: 0 12px 12px 0;
    border-left: 1px solid @color0;
}
```

Les modules sont regroupes en "ilots" (groupes visuels). Certains modules partagent une bordure continue : l'horloge et les workspaces forment un ilot au centre. Les coins arrondis sont appliques seulement aux extremites du groupe.

Chaque module a un fond semi-transparent `rgba(30, 30, 46, 0.85)` et une bordure coloree par Pywal. L'animation `blink` fait clignoter la batterie quand elle est faible.

---

## 7. kitty.conf

**Fichier :** `kitty/.config/kitty/kitty.conf`

Kitty est l'emulateur de terminal.

```conf
font_family      CaskaydiaCove Nerd Font Mono
font_size        11.0
background_opacity 0.85
window_padding_width 8
include ~/.cache/wal/colors-kitty.conf
```

- **Police** : CaskaydiaCove Nerd Font (supporte les icones/glyphes).
- **Opacite** : 85% -- le fond d'ecran est visible a travers le terminal.
- **include** : importe les couleurs Pywal pour que le terminal suive le theme global.

```conf
cursor_shape block
cursor_blink_interval 0
scrollback_lines 10000
copy_on_select yes
tab_bar_style powerline
shell bash
editor micro
```

- Curseur en bloc sans clignotement.
- 10000 lignes de defilement en memoire.
- `copy_on_select` : le texte selectionne est automatiquement copie.
- Onglets style Powerline (fleches).
- `micro` comme editeur par defaut (plus simple que vim/nano).

---

## 8. Mako config

**Fichier :** `mako/.config/mako/config`

Mako est le daemon de notifications (popups en haut a droite).

```conf
anchor=top-right
font=JetBrains Mono Nerd Font 10
background-color=#1e1e2e
border-color=#89b4fa
border-radius=10
default-timeout=5000
icon-path=/usr/share/icons/Papirus-Dark
on-button-left=dismiss
on-button-right=dismiss-all
include=~/.cache/wal/colors-mako
```

- `anchor=top-right` : les notifications apparaissent en haut a droite.
- `default-timeout=5000` : chaque notification disparait apres 5 secondes.
- `group-by=app-name` : les notifications d'une meme application sont regroupees.
- La derniere ligne importe les couleurs Pywal pour harmoniser les notifications avec le theme.

---

## 9. Wofi (config + style.css)

**Fichiers :** `wofi/.config/wofi/config` et `wofi/.config/wofi/style.css`

Wofi est le lanceur d'applications (equivalent du menu Demarrer), ouvert avec Super + D.

Le fichier `config` active les icones d'applications (`allow_images=true`), ce qui affiche les icones natives a cote du nom des applications.

```css
window {
    background-color: rgba(30, 30, 46, 0.9);
    border: 2px solid rgba(137, 180, 250, 0.8);
    border-radius: 12px;
}
#entry:selected {
    background-color: rgba(137, 180, 250, 0.4);
    font-weight: bold;
}
```

Design coherent avec le reste : fond sombre semi-transparent, bordures bleutees, coins arrondis. L'element selectionne est mis en surbrillance.

---

## 10. starship.toml

**Fichier :** `starship/.config/starship.toml`

Starship est un prompt (invite de commande) personnalisable. Il remplace le prompt bash par defaut.

```toml
format = """
[...](bold blue)$username$hostname$directory$git_branch$git_status
[...](bold blue)$character"""
```

Le prompt est sur deux lignes :
- **Ligne 1** : nom d'utilisateur, hostname, repertoire courant (tronque a 3 niveaux), branche git et statut git.
- **Ligne 2** : le caractere de saisie (`>`) qui devient vert si la derniere commande a reussi, rouge sinon.

```toml
[directory]
truncation_length = 3
style = "bold cyan"

[git_branch]
symbol = " "
style = "bold purple"
```

Le chemin du repertoire n'affiche que les 3 derniers niveaux. La branche git est affichee en violet avec une icone.

---

## 11. GTK settings.ini

**Fichier :** `gtk/.config/gtk-3.0/settings.ini`

Configure l'apparence des applications GTK (Nautilus, Firefox, etc.).

```ini
gtk-theme-name=catppuccin-mocha-blue-standard+default
gtk-icon-theme-name=Papirus-Dark
gtk-font-name=CaskaydiaCove Nerd Font Mono 11
gtk-cursor-theme-name=capitaine-cursors
gtk-cursor-theme-size=24
gtk-application-prefer-dark-theme=1
```

- **Theme** : Catppuccin Mocha (palette sombre et chaleureuse).
- **Icones** : Papirus-Dark (icones plates modernes).
- **Curseur** : Capitaine Cursors taille 24.
- **Mode sombre** force pour toutes les applications GTK.
- L'antialiasing et le hinting ameliorent le rendu des polices.

---

## 12. .bashrc

**Fichier :** `bash/.bashrc`

Configure le shell bash pour les sessions interactives.

```bash
[[ $- != *i* ]] && return
```

Cette ligne quitte le fichier si le shell n'est pas interactif (par exemple lors de l'execution d'un script). Cela evite des effets de bord.

```bash
alias ls='ls --color=auto'
alias ll='ls -lah'
alias gs='git status'
alias ga='git add'
alias gc='git commit -m'
alias update='sudo pacman -Syu'
alias claude='claude --dangerously-skip-permissions'
```

Les **alias** sont des raccourcis. `ll` affiche les fichiers en liste detaillee, `gs` remplace `git status`, `update` met a jour le systeme. `claude` lance Claude Code avec le flag `--dangerously-skip-permissions`, ce qui active le bypass mode dans le cycle Shift+Tab (permet de valider les actions sans confirmation manuelle).

```bash
HISTSIZE=10000
shopt -s histappend
eval "$(starship init bash)"
```

- Conserve les 10000 dernieres commandes dans l'historique.
- `histappend` : ajoute au fichier d'historique au lieu de l'ecraser.
- Initialise le prompt Starship.

```bash
[[ -f ~/.cache/wal/sequences ]] && (cat ~/.cache/wal/sequences &)
```

Applique les couleurs Pywal au terminal a chaque ouverture.

---

## 13. .bash_profile

**Fichier :** `bash/.bash_profile`

Execute au login (connexion de l'utilisateur, avant le bureau).

```bash
[[ -f ~/.bashrc ]] && . ~/.bashrc

if [ -z "$DISPLAY" ] && [ "$XDG_VTNR" = 1 ]; then
    exec Hyprland
fi
```

- Charge `.bashrc` pour avoir les alias et le prompt.
- Si aucun serveur graphique n'est lance (`$DISPLAY` est vide) et qu'on est sur le premier terminal virtuel (TTY1), lance automatiquement Hyprland. Cela permet de demarrer le bureau sans display manager si necessaire.

---

## 14. Templates Pywal

**Dossier :** `pywal/.config/wal/templates/`

Pywal genere une palette de couleurs a partir d'un fond d'ecran. Ces templates definissent comment ces couleurs sont exportees vers chaque application.

### colors-hyprland.conf

```conf
$background = rgb({background.strip})
$color1 = rgb({color1.strip})
```

Cree des variables Hyprland (`$color1`, `$color2`...) utilisees dans `hyprland.conf` pour les bordures de fenetres. `{color1.strip}` est remplace par la valeur hexadecimale sans le `#`.

### colors-waybar.css

```css
@define-color background {background};
@define-color color1 {color1};
```

Cree des variables CSS GTK (`@color1`, `@foreground`...) utilisees dans `style.css` de Waybar.

### colors-kitty.conf

```conf
foreground {foreground}
background {background}
color0 {color0}
```

Definit les 16 couleurs du terminal Kitty au format attendu par Kitty.

### colors-mako

```conf
background-color={background}
text-color={foreground}
border-color={color1}
```

Surcharge les couleurs de Mako. Ce fichier est inclus via `include=` dans la config Mako.

### Fonctionnement global

Quand vous lancez `wal -i ~/50-59_medias/51_fonds_ecran/wallpaper.jpg`, Pywal :
1. Analyse les couleurs dominantes de l'image.
2. Remplit ces templates avec les couleurs extraites.
3. Place les fichiers generes dans `~/.cache/wal/`.
4. Toutes les applications qui incluent ces fichiers adoptent automatiquement le nouveau theme.

---

## 15. install.sh

**Fichier :** `install.sh`

Script d'installation automatique en 9 etapes.

### Gestion des erreurs

```bash
ERRORS=()
run_step() {
    local step_name="$1"; shift
    if ! "$@"; then
        ERRORS+=("$step_name")
    fi
}
```

Les erreurs sont collectees dans un tableau sans arreter le script. A la fin, un rapport affiche les etapes qui ont echoue.

### Etapes principales

**[1/9] Mise a jour** : `sudo pacman -Syu` met a jour tous les paquets existants.

**[2/9] Paquets officiels** : installe environ 80 paquets depuis les depots officiels, repartis en categories :
- Hyprland et ses outils (hyprpaper, hyprlock, hypridle...)
- Audio (pipewire, pipewire-jack, wireplumber, pavucontrol)
- Reseau et Bluetooth (NetworkManager, wpa_supplicant, bluez, blueman)
- Applications (brave, gimp, onlyoffice, xournalpp, mpv...)
- Outils de dev (git, docker, docker-compose, cmake, github-cli, typst, uv)
- Drivers GPU AMD (vulkan-radeon, xf86-video-amdgpu)
- Outils systeme (smartmontools, power-profiles-daemon, zram-generator, btrfs-progs, borg, syncthing)
- Polices (CaskaydiaCove, JetBrains Mono, Inconsolata, Inter, Noto, Font Awesome)
- Pywal, gammastep, wtype, et utilitaires divers

**[3/9] Yay** : installe `yay`, un outil pour acceder a l'AUR (Arch User Repository), un depot communautaire de paquets supplementaires.

**[4/9] Paquets AUR** : installe des applications non disponibles dans les depots officiels (Brave, VS Code, Discord/Vesktop, Mullvad VPN, OnlyOffice, Claude Code, etc.).

**[5/9] Plugins Hyprland** : installe le plugin `hyprexpo` qui ajoute une vue d'ensemble des workspaces (comme Mission Control sur macOS).

**[6/9] Services** : active les services systemd necessaires au demarrage :
```bash
sudo systemctl enable NetworkManager
sudo systemctl enable bluetooth
sudo systemctl enable docker
sudo ufw enable
systemctl --user enable --now syncthing
```

Active aussi le pare-feu (ufw), Syncthing et ajoute l'utilisateur aux groupes `docker` et `video`.

**[7/9] Dossiers** : cree `~/50-59_medias/51_fonds_ecran` (architecture Johnny Decimal).

**[8/9] Dotfiles** : utilise GNU Stow pour deployer les fichiers de configuration :
```bash
stow */
wal --theme base16-mocha -n -e
ln -sf ~/.cache/wal/colors-waybar.css ~/.config/waybar/colors-waybar.css
```

`stow */` cree des liens symboliques de chaque dossier du depot vers `~/.config/`. Le theme Pywal initial est applique, et le fichier CSS de Waybar est lie manuellement.

**[9/9] Display manager** : active `ly`, un gestionnaire de connexion minimaliste en mode texte.

### Rapport final

Le script affiche un resume avec le nombre d'avertissements et les prochaines etapes manuelles : telecharger un fond d'ecran, lancer Pywal, et redemarrer.

---

## 16. Scripts de maintenance

**Dossier :** `maintenance/.local/bin/` et `maintenance/.config/systemd/user/`

Le package `maintenance/` contient 9 scripts et 8 timers systemd pour automatiser la
maintenance systeme et la gestion des notes Obsidian.

### Paquets requis

Les paquets `borg` et `pacman-contrib` sont inclus dans `install.sh` :
- `borg` : backup avec deduplication + chiffrement
- `pacman-contrib` : fournit `paccache` pour le nettoyage du cache pacman

### Scripts de backup

#### borg_backup.sh (manuel)

Backup chiffre vers disque externe avec deduplication.

```bash
# Brancher le disque externe, puis :
borg_backup.sh
```

- **Init automatique** : si le depot borg n'existe pas, le script l'initialise avec `repokey-blake2`
- **Compression** : zstd niveau 6
- **Couverture** : tous les repertoires Johnny Decimal, dotfiles, .ssh, .gnupg, .claude
- **Exclusions** : .cache, telechargements/, node_modules, __pycache__, .venv, .git, .mozilla, .electron, Trash
- **Retention** : 6 mois (`--keep-monthly=6`)
- **Verification** : `borg check --last 1` apres chaque backup
- **Passphrase** : lue depuis `~/10-19_personnel/14_securite/.borg_passphrase` (chmod 600)

#### borg_backup_reminder.sh (timer : 1er du mois, 9h)

Envoie une notification critique persistante et ajoute une tache dans la daily note Obsidian du jour.

#### btrfs_snapshot.sh (timer systeme : dimanche, 3h)

Cree un snapshot read-only de `@home` et supprime les plus anciens au-dela de 4 snapshots.
Necessite les droits root (service systeme).

### Scripts de maintenance systeme

#### cache_cleanup.sh (timer : 15 du mois, 14h)

Nettoie les caches par categorie :

| Categorie | Commande |
|-----------|----------|
| Cache pacman | `sudo paccache -r -k 2` (garde 2 versions) |
| Cache yay | `rm -rf ~/.cache/yay/*` |
| Cache pip | `pip cache purge` |
| Electron/Chromium | Supprime CacheStorage des navigateurs |
| Thumbnails | `rm -rf ~/.cache/thumbnails/*` |
| Corbeille | `rm -rf ~/.local/share/Trash/*` |

Affiche un resume avec l'espace libere par categorie.

#### orphan_check.sh (timer : 15 du mois, 14h30)

Detecte les paquets orphelins (`pacman -Qtdq`) et envoie une notification. Ne supprime
jamais rien automatiquement.

### Scripts Obsidian

#### daily_note_create.sh (timer : chaque jour, 7h)

Cree automatiquement la daily note du jour dans `taches/daily/archives/YYYY/MM/` avec le
template standard (frontmatter + 5 sections).

#### daily_task_carryover.sh (timer : chaque jour, 7h05)

Lit la daily note de la veille, extrait les taches non cochees (`- [ ]`) des sections
"Taches du jour" et "Taches avec deadline", et les copie dans la note du jour.

#### backlog_review_reminder.sh (timer : lundi, 9h)

Compte les taches non cochees dans le fichier backlog et envoie un rappel avec le nombre
de taches en attente. Ajoute aussi une tache de review dans la daily note du jour.

#### monthly_review.sh (timer : dernier jour du mois, 20h)

Parcourt toutes les daily notes du mois, calcule le taux de completion et le streak de
l'habitude "Coder au moins 1h", puis genere une note resume dans le dossier du mois.

### Timers systemd

Les timers utilisent `Persistent=true` : si le PC etait eteint au moment prevu, l'action
se declenche au prochain demarrage.

```bash
# Verifier les timers actifs
systemctl --user list-timers --all
sudo systemctl list-timers | grep btrfs

# Declencher manuellement
systemctl --user start daily-note.service
systemctl --user start cache-cleanup.service

# Voir les logs
journalctl --user -u daily-note.service -n 20

# Desactiver temporairement un timer
systemctl --user stop cache-cleanup.timer
systemctl --user start cache-cleanup.timer  # reactiver
```
