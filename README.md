# 💎 Dotfiles Arch Linux + Hyprland

Configuration personnalisée complète pour Arch Linux avec Hyprland.

Configuration active depuis septembre 2026 : `hyprland.lua` et `conf/*.lua`.
Voir la [configuration Hyprland](hypr/.config/hypr/README.md) et le
[correctif Waybar pour Lua](waybar/.config/waybar/README.md) pour les fichiers
actifs, les vérifications et la compilation locale de Waybar.

![Arch](https://img.shields.io/badge/Arch-Linux-1793D1?logo=arch-linux&logoColor=white)
![Hyprland](https://img.shields.io/badge/Hyprland-Wayland-58E1FF)
![Status](https://img.shields.io/badge/Status-Production-success)

## 🎯 Aperçu

- **OS** : Arch Linux
- **Compositor** : Hyprland (Wayland)
- **Terminal** : Kitty
- **Shell** : Bash + Starship
- **Bar** : Waybar (îlots personnalisés)
- **Launcher** : Wofi
- **Theme** : Pywal dynamique

## ✨ Features

- 🖥️ **Multi-écrans** : Support 3 écrans (laptop + 2 externes) avec bande glissante circulaire
- **Gestes trackpad** : navigation native à trois doigts entre les bureaux
- 🎨 **Blur & transparence** : Optimisé AMD
- 🌈 **Thème dynamique** : Pywal s'adapte au wallpaper
- 🏝️ **Waybar en îlots** : Modules groupés avec séparateurs, design flottant
- 🚀 **Wofi avec icônes** : Lanceur d'applications avec icônes natives
- 🤖 **Claude Code** : Cheat sheet intégrée (SUPER+ALT+C), logo dans Waybar
- 💰 **Monero** : Wallet GUI intégré
- 🔐 **VPN** : Mullvad
- **Config modulaire** : Hyprland en Lua (`hyprland.lua` et `conf/*.lua`)
- 💾 **Backup borg** : Backup chiffré avec déduplication vers disque externe
- 🔧 **Maintenance auto** : Nettoyage cache, orphelins, snapshots Btrfs via systemd timers
- 📝 **Obsidian auto** : Daily notes, report de tâches, review mensuelle automatisés

## 📦 Applications

**Productivité**
- Brave Browser
- VS Code
- GitHub Desktop
- Monero GUI

**Communication**
- Vesktop (Discord)
- Telegram

**Créativité**
- GIMP
- OnlyOffice
- Xournal++

**Système**
- Mullvad VPN
- Bitwarden
- btop

## 🚀 Installation

### 1. Installer Arch de base

Suivre `INSTALL.md` pour l'installation complète depuis zéro.

### 2. Cloner ce repo

```bash
cd ~
git clone https://github.com/[votre-username]/dotfiles.git
cd dotfiles
```

### 3. Exécuter le script

```bash
chmod +x install.sh
./install.sh
```

### 4. Activer dotfiles

```bash
stow */
```

### 5. Wallpaper et thème

```bash
# Télécharger un wallpaper
mkdir -p ~/50-59_medias/51_fonds_ecran
wget -O ~/50-59_medias/51_fonds_ecran/wallpaper.jpg "https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=1920&q=80"

# Générer thème
wal -i ~/50-59_medias/51_fonds_ecran/wallpaper.jpg -n
```

### 6. Reboot

```bash
sudo reboot
```

## 📁 Structure

```
dotfiles/
├── hypr/                      # Hyprland config
│   └── .config/hypr/
│       ├── hyprland.conf      # Fichier racine (sources conf.d/)
│       ├── conf.d/            # 7 sous-fichiers modulaires
│       │   ├── monitors.conf
│       │   ├── autostart.conf
│       │   ├── input.conf
│       │   ├── appearance.conf
│       │   ├── layout.conf
│       │   ├── keybinds.conf
│       │   └── windowrules.conf
│       ├── hyprlock.conf
│       ├── hypridle.conf
│       ├── hyprpaper.conf
│       └── scripts/
│           └── workspace-strip.sh
├── waybar/                    # Barre + scripts + icônes
│   └── .config/waybar/
│       ├── config             # Modules JSON (îlots groupés)
│       ├── style.css          # CSS avec couleurs Pywal
│       ├── icons/             # claude.png, claude-64.png
│       └── scripts/           # 13 scripts (status, toggle, etc.)
├── kitty/                     # Terminal
├── mako/                      # Notifications
├── wofi/                      # Launcher (config + style)
├── starship/                  # Prompt
├── gtk/                       # Thèmes GTK
├── bash/                      # Shell
├── pywal/                     # Templates couleurs
├── mpv/                       # Lecteur multimedia
│   └── .config/mpv/
│       ├── mpv.conf           # Config video/audio/OSD
│       └── input.conf         # Keybindings personnalises
├── mimeapps/                  # Associations de fichiers par defaut
│   └── .config/mimeapps.list  # Types MIME -> applications (video, audio, images, PDF, etc.)
├── maintenance/               # Backup borg + maintenance auto
│   ├── .local/bin/            # 9 scripts (backup, cleanup, Obsidian)
│   └── .config/systemd/user/  # 14 timers + services systemd
├── install.sh                 # Script auto
└── INSTALL.md                 # Guide complet
```

## ⌨️ Keybinds principaux

| Touche | Action |
|--------|--------|
| `SUPER + Return` | Terminal |
| `SUPER + D` | Launcher (Wofi) |
| `SUPER + B` | Browser (Brave) |
| `SUPER + C` | VS Code |
| `SUPER + N` | Obsidian |
| `SUPER + M` | Monero GUI |
| `SUPER + A` | Overview (hyprexpo) |
| `SUPER + Q` | Fermer fenêtre |
| `SUPER + L` | Verrouiller |
| `SUPER + K` | Raccourcis visuels |
| `SUPER + ALT + C` | Claude Code Cheat Sheet |
| `SUPER + ALT + ←/→` | Bande glissante workspaces |
| `SUPER + SHIFT + C` | Pipette couleur |
| `Print` | Screenshot (région) |
| `Media keys` | Volume, luminosité, lecture |

## 🖼️ Workspaces

6 workspaces persistants (1-6) + 1 dynamique (9), affichés comme des points (●) dans Waybar. Les workspaces sont répartis sur 3 écrans en bande glissante circulaire. Certaines applications s'ouvrent automatiquement sur un workspace dédié via les window rules.

## 🎨 Thème

Le thème s'adapte automatiquement à votre wallpaper grâce à **pywal** :
- Couleurs Hyprland
- Couleurs Waybar
- Couleurs Kitty
- Couleurs Mako

## 🔧 Multi-écrans

Configuration pour 3 écrans :
- Laptop (centre) : eDP-1
- Externe gauche : HDMI-A-1
- Externe droite : DP-2

Keybinds :
- `SUPER + ,` : Focus écran gauche
- `SUPER + .` : Focus écran droite
- `SUPER + /` : Focus laptop

## 📊 Consommation

- **RAM idle** : ~266 MB
- **RAM usage normal** : ~1.6 GB
- **Disque** : ~15 GB
- **GPU** : 10-15% (avec blur)

## 🆘 Support

Tout est documenté dans `INSTALL.md` !

## 📝 License

MIT

## 🙏 Crédits

- [Hyprland](https://github.com/hyprwm/Hyprland)
- [Waybar](https://github.com/Alexays/Waybar)
- [Pywal](https://github.com/dylanaraps/pywal)
- Community Arch Linux

---

**Fait avec ❤️ pour une config Hyprland parfaite**
