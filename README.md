# 💎 Dotfiles Arch Linux + Hyprland

Configuration personnalisée complète pour Arch Linux avec Hyprland.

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

- 🖥️ **Multi-écrans** : Support 3 écrans (laptop + 2 externes)
- 🖱️ **Gestes trackpad** : 3/4 doigts (hyprgrass)
- 🔍 **Overview** : Vue d'ensemble workspaces (hyprexpo)
- 🎨 **Blur & transparence** : Optimisé AMD
- 🌈 **Thème dynamique** : Pywal s'adapte au wallpaper
- 🤖 **IA locale** : Ollama + Open WebUI
- 🎤 **Speech-to-text** : Français (nerd-dictation)
- 💰 **Monero** : Wallet GUI intégré
- 🔐 **VPN** : Mullvad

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
- FreeCAD
- LibreOffice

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
git clone https://github.com/[votre-username]/archlinux_hyprland_dotfiles.git
cd archlinux_hyprland_dotfiles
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
wget -O ~/Pictures/wallpaper.jpg "https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=1920&q=80"

# Générer thème
wal -i ~/Pictures/wallpaper.jpg -n
```

### 6. Reboot

```bash
sudo reboot
```

## 📁 Structure

```
dotfiles/
├── hypr/          # Hyprland config
├── waybar/        # Barre + scripts
├── kitty/         # Terminal
├── mako/          # Notifications
├── wofi/          # Launcher
├── starship/      # Prompt
├── gtk/           # Thèmes GTK
├── bash/          # Shell
├── install.sh     # Script auto
└── INSTALL.md     # Guide complet
```

## ⌨️ Keybinds principaux

| Touche | Action |
|--------|--------|
| `SUPER + Return` | Terminal |
| `SUPER + D` | Launcher |
| `SUPER + B` | Browser |
| `SUPER + M` | Monero GUI |
| `SUPER + A` | Overview |
| `SUPER + Q` | Fermer |
| `SUPER + L` | Lock |
| `Print` | Screenshot |
| `3 doigts →` | Workspace suivant |
| `4 doigts ↑` | Overview |

## 🖼️ Workspaces

- **1** : 💻 Dev (VS Code, GitHub)
- **2** : 💰 Monero
- **3** : 🌐 Web (Brave)
- **4** : 🎮 Media (VLC)
- **5** : 📁 Files
- **9** : ⚙️ Settings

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
- Externe droite : HDMI-A-2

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
