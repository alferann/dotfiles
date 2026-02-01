# 📖 Guide d'installation

Installation complète Arch Linux + Hyprland de A à Z.

## 📋 Prérequis

- Clé USB 8 GB
- Connexion Internet
- PC : AMD Ryzen 7000 / 16GB RAM / 300GB SSD

## 🔧 Étape 1 : Créer clé USB

Sur votre système actuel :

```bash
# Télécharger ISO depuis https://archlinux.org/download/
wget https://mirror.rackspace.com/archlinux/iso/latest/archlinux-x86_64.iso

# Créer clé (⚠️ vérifier /dev/sdX)
sudo dd if=archlinux-*.iso of=/dev/sdX bs=4M status=progress oflag=sync
```

## ⚙️ Étape 2 : Configuration BIOS

1. Booter sur clé USB
2. Accéder BIOS (DEL / F2)
3. Activer **UEFI mode**
4. Désactiver **Secure Boot**
5. Désactiver **Fast Boot**

## 💻 Étape 3 : Installation Arch

### Boot sur clé

Sélectionner "Arch Linux install medium" et Enter

### Vérifications

```bash
# Mode UEFI
ls /sys/firmware/efi/efivars

# Internet
ping -c 3 archlinux.org

# Clavier FR
loadkeys fr
```

### Lancer archinstall

```bash
archinstall
```

**Configuration :**

1. **Language** : English (US)
2. **Keyboard** : fr
3. **Mirror** : France
4. **Disk** : /dev/nvme0n1 → btrfs
5. **Bootloader** : Grub
6. **Swap** : Yes (8GB)
7. **Hostname** : arch-hyprland
8. **Root password** : [votre mot de passe]
9. **User** : [votre nom] + sudo : Yes
10. **Profile** : Desktop → Hyprland
11. **Audio** : PipeWire
12. **Graphics** : AMD / ATI
13. **Network** : NetworkManager
14. **Timezone** : Europe/Paris
15. **NTP** : Yes

**Vérifier puis Install !**

### Post-install

Quand demandé :

```bash
arch-chroot /mnt

# Locales
nano /etc/locale.gen
# Décommenter : fr_FR.UTF-8 UTF-8 et en_US.UTF-8 UTF-8

locale-gen
echo "LANG=fr_FR.UTF-8" > /etc/locale.conf
echo "KEYMAP=fr" > /etc/vconsole.conf

exit
reboot
```

## 🚀 Étape 4 : Premier boot

```bash
# Login
arch-hyprland login: [votre nom]
Password: [votre mot de passe]

# Test internet
ping -c 3 archlinux.org
```

## 📥 Étape 5 : Installation dotfiles

```bash
# Cloner ce repo
cd ~
git clone https://github.com/[votre-username]/archlinux_hyprland_dotfiles.git
cd archlinux_hyprland_dotfiles

# Exécuter script
chmod +x install.sh
./install.sh
```

**Le script installe :**
- Tous les paquets (officiels + AUR)
- Plugins Hyprland (hyprexpo, hyprgrass)
- Services (NetworkManager, Bluetooth, Mullvad, Ollama)

⏱️ Durée : 30-45 minutes

## 🎨 Étape 6 : Activer configurations

```bash
# Activer dotfiles
cd ~/archlinux_hyprland_dotfiles
stow */

# Télécharger wallpaper
wget -O ~/Pictures/wallpaper.jpg "https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=1920&q=80"

# Générer thème
wal -i ~/Pictures/wallpaper.jpg -n
```

## 🔄 Étape 7 : Reboot

```bash
sudo reboot
```

**Au redémarrage :**
- ly (display manager) démarre
- Login graphique
- Hyprland se lance automatiquement

## ✅ Vérifications

### Tests de base

```bash
# Keybinds
SUPER + Return   # Terminal
SUPER + D        # Launcher
SUPER + B        # Brave
SUPER + M        # Monero
SUPER + A        # Overview

# Trackpad
# 3 doigts horizontal → change workspace
# 4 doigts haut → overview

# Multi-écrans
SUPER + ,        # Focus gauche
SUPER + .        # Focus droite
```

### Services

```bash
systemctl status NetworkManager
systemctl status bluetooth
systemctl status mullvad-daemon
systemctl status ollama
```

## 🎯 Post-installation

### IA locale (Open WebUI)

```bash
docker run -d -p 3000:8080 \
  -v open-webui:/app/backend/data \
  --name open-webui \
  --restart always \
  ghcr.io/open-webui/open-webui:main

ollama pull llama3.2
```

Accès : http://localhost:3000 ou `SUPER + I`

### Speech-to-text

```bash
mkdir -p ~/.local/share/nerd-dictation
cd ~/.local/share/nerd-dictation
wget https://alphacephei.com/vosk/models/vosk-model-small-fr-0.22.zip
unzip vosk-model-small-fr-0.22.zip
mv vosk-model-small-fr-0.22 model-fr
```

**Utilisation :**
- `SUPER + S` : Démarrer
- `SUPER + SHIFT + S` : Arrêter

### Monero GUI

**Premier lancement :**
- `SUPER + M`
- Créer/Restaurer wallet
- Synchronisation blockchain

## 🔧 Configuration multi-écrans

Si écrans externes :

```bash
# Voir configuration
hyprctl monitors

# Ajuster dans ~/.config/hypr/hyprland.conf si nécessaire
# Ou utiliser wdisplays (GUI)
wdisplays
```

## 📝 Personnalisation

### Changer wallpaper

```bash
# Via script Waybar
# Clic 🎨 dans Waybar → Wallpaper picker

# Ou manuellement
cp [nouveau wallpaper] ~/Pictures/wallpaper.jpg
wal -i ~/Pictures/wallpaper.jpg -n
hyprctl hyprpaper wallpaper ",~/Pictures/wallpaper.jpg"
pkill waybar && waybar &
```

### Changer thème GTK

```bash
# Via GUI
nwg-look

# Ou CLI
gsettings set org.gnome.desktop.interface gtk-theme "Catppuccin-Mocha-Standard-Blue-Dark"
```

## 🆘 Dépannage

### Hyprland ne démarre pas

```bash
# Voir logs
journalctl -xe | grep hyprland

# Tester en verbose
Hyprland -v
```

### Trackpad ne fonctionne pas

```bash
# Vérifier
libinput list-devices | grep -i touchpad

# Tester events
sudo libinput debug-events
```

### Pas d'internet

```bash
sudo systemctl restart NetworkManager

# WiFi
nmtui
```

### Multi-écrans problèmes

```bash
# Lister écrans
hyprctl monitors

# Forcer détection
hyprctl dispatch dpms on

# Config GUI
wdisplays
```

## 📚 Ressources

- [Arch Wiki](https://wiki.archlinux.org/)
- [Hyprland Wiki](https://wiki.hyprland.org/)
- [Ce repo README](README.md)

---

**Installation terminée ! Profitez ! 🎉**
