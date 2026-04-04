# Guide d'installation

Installation complete Arch Linux + Hyprland de A a Z.

## Preparation

### Prerequis materiel

- **Cle USB** : 8 GB minimum (sera effacee)
- **Config minimale** :
  - CPU : x86_64 (Intel ou AMD)
  - GPU : Intel, AMD ou NVIDIA (AMD recommande pour Wayland)
  - RAM : 4 GB minimum (8 GB recommande)
  - SSD : 50 GB minimum
- **Connexion Internet** : Ethernet recommande (WiFi possible)
- **Clavier** : AZERTY francais

### Outils recommandes

- Disque externe pour backup
- Cable Ethernet (plus fiable que WiFi pour l'installation)
- Souris USB (au cas ou)

### Informations a noter AVANT l'installation

```
Mot de passe WiFi : ___________________
Nom du reseau WiFi : _________________
Coordonnees GPS (pour gammastep) : ___.___ : ___.___
Username souhaite : __________________
Hostname souhaite : __________________
Timezone : Europe/Paris
```

### Sauvegardes importantes

**ATTENTION** : L'installation effacera TOUT le disque !

Sur votre systeme actuel, sauvegardez :

```bash
# Creer dossier backup
mkdir -p ~/backup-avant-arch
cd ~/backup-avant-arch

# Documents personnels
cp -r ~/Documents ./
cp -r ~/Pictures ./
cp -r ~/Videos ./
cp -r ~/Downloads ./

# Configurations SSH (important !)
cp -r ~/.ssh ./ssh-backup

# Configs applications
cp -r ~/.config ./config-backup

# Git config global
cp ~/.gitconfig ./gitconfig-backup 2>/dev/null || true

# Historique bash
cp ~/.bash_history ./bash_history 2>/dev/null || true

# Bookmarks navigateur
# Brave : utiliser plutot le Sync Brave (compte en ligne)
# Firefox : utiliser Firefox Sync

# Liste des paquets actuels (pour reference)
# Debian/Ubuntu :
dpkg --get-selections > installed-packages.txt
# Arch :
pacman -Qqe > installed-packages.txt 2>/dev/null || true

# Copier sur disque externe
cd ~
rsync -av --progress backup-avant-arch /media/$USER/DISQUE_EXTERNE/
```

### Specifications de la configuration

| Composant | Choix | Raison |
|-----------|-------|--------|
| **OS** | Arch Linux | Rolling release, controle total |
| **Compositor** | Hyprland | Wayland moderne, performant |
| **Display Manager** | ly | TUI minimaliste |
| **Shell** | Bash + Starship | Standard + prompt moderne |
| **Terminal** | Kitty | GPU accelerated |
| **File Manager** | Nautilus | Moderne, integre |
| **Bar** | Waybar | Hautement configurable |
| **Launcher** | Wofi | Simple, efficace |
| **Lock Screen** | hyprlock | Natif Hyprland |
| **Notifications** | Mako | Leger |
| **Polices** | Cascadia Code Nerd + JetBrains Mono Nerd | Ligatures + icones |
| **Theme** | Pywal + Arc-Dark/Catppuccin/Nordic | Dynamique |
| **Audio** | PipeWire | Moderne |
| **Reseau** | NetworkManager | Standard |

**Consommation ressources estimee :**

| Metrique | Valeur |
|----------|--------|
| RAM idle | ~266 MB |
| RAM usage normal | ~1.6 GB |
| Disque installation | ~15 GB |
| GPU idle | 10-15% (avec blur) |
| Boot time | ~5-10 secondes |

---

## Etape 1 : Creer cle USB

Sur votre systeme actuel :

```bash
# Telecharger ISO depuis https://archlinux.org/download/
cd ~/Downloads
wget https://mirror.rackspace.com/archlinux/iso/latest/archlinux-x86_64.iso

# Telecharger checksums pour verification
wget https://mirror.rackspace.com/archlinux/iso/latest/sha256sums.txt

# Verifier integrite (IMPORTANT !)
sha256sum -c sha256sums.txt 2>&1 | grep OK
# Resultat attendu : archlinux-*-x86_64.iso: OK
# Si pas "OK" -> Retelecharger l'ISO !
```

**Identifier la cle USB :**

```bash
# AVANT d'inserer la cle
lsblk

# Inserer la cle USB

# APRES avoir insere la cle
lsblk

# Reperer le NOUVEAU peripherique (ex: /dev/sdb)
# VERIFIER 3 FOIS que c'est bien la cle !
```

**Creer la cle bootable :**

```bash
# Demonter la cle si montee
sudo umount /dev/sdX* 2>/dev/null || true

# Creer cle bootable (REMPLACER /dev/sdX par VOTRE cle)
sudo dd if=archlinux-*.iso of=/dev/sdX bs=4M status=progress oflag=sync

# Synchroniser
sync

# Verifier que la cle est bootable
lsblk -f
# Resultat attendu : iso9660 ARCH_*

# Retirer proprement
sudo eject /dev/sdX
```

---

## Etape 2 : Configuration BIOS

### Acceder au BIOS

1. **Eteindre completement** le PC
2. **Inserer** la cle USB Arch
3. **Allumer** le PC
4. **Appuyer immediatement** sur :
   - `DEL` (Delete) - La plupart des cartes meres
   - `F2` - Laptops Dell, Lenovo
   - `F10` - HP
   - `F12` - Certains Asus
   - `ESC` - Autre Asus

### Parametres a verifier/modifier

#### 1. Boot Mode -> UEFI

```
Advanced -> Boot -> Boot Mode -> UEFI
Desactiver : Legacy / CSM / Compatibility Mode
```

**Pourquoi ?** Arch moderne necessite UEFI.

#### 2. Secure Boot -> Disabled

```
Security -> Secure Boot -> Disabled
```

**Pourquoi ?** Secure Boot bloque les OS Linux non signes.

#### 3. Fast Boot -> Disabled

```
Boot -> Fast Boot -> Disabled
```

**Pourquoi ?** Fast Boot peut empecher le boot USB.

#### 4. Boot Order -> USB First

```
Boot -> Boot Priority / Boot Order -> Mettre USB en premier
Ou noter la touche pour Boot Menu (souvent F8, F11, F12)
```

#### 5. SATA Mode -> AHCI

```
Advanced -> SATA Configuration -> SATA Mode -> AHCI (PAS RAID)
```

**Pourquoi ?** AHCI est le mode standard pour Linux.

#### 6. Options additionnelles (optionnel)

```
# Si vous utilisez Docker ou des VMs :
Intel Virtualization (VT-x) / AMD-V -> Enabled

# Pour GPU passthrough :
IOMMU -> Enabled

# Pour AMD avec GPU integre :
Integrated Graphics -> Enabled
```

### Sauvegarder et redemarrer

```
Save & Exit -> Save Changes and Exit (ou F10 -> Yes)
```

Le PC va redemarrer et booter sur la cle USB Arch.

**Si le PC boot sur le disque dur au lieu de l'USB :**
- Retourner au BIOS
- Utiliser le Boot Menu (F8/F11/F12) au demarrage
- Selectionner manuellement la cle USB

---

## Etape 3 : Installation Arch

### Boot sur cle

Selectionner "Arch Linux install medium (x86_64, UEFI)" et Enter.

Apres ~30 secondes, vous arrivez au shell :

```
root@archiso ~ #
```

### Verifications essentielles

```bash
# 1. Clavier FR (IMPORTANT : faire en premier pour que le mot de passe soit defini en AZERTY)
loadkeys fr

# 2. Mode UEFI (doit afficher une liste de fichiers)
ls /sys/firmware/efi/efivars
# Si erreur "No such file" -> retourner au BIOS et activer UEFI

# 3. Internet
ping -c 3 archlinux.org
# Si ca ne marche pas -> voir "Connection WiFi" ci-dessous

# 4. Synchronisation horloge
timedatectl set-ntp true
```

### Connection WiFi (si pas d'Ethernet)

```bash
# Lancer iwctl (outil WiFi interactif)
iwctl

# Dans le prompt [iwd]# :
device list                          # Lister les devices WiFi
station wlan0 scan                   # Scanner les reseaux
station wlan0 get-networks           # Lister les reseaux disponibles
station wlan0 connect "VotreWiFi"    # Se connecter (mot de passe demande)
exit                                 # Quitter iwctl

# Verifier connexion
ping -c 3 archlinux.org
```

### Lancer archinstall

```bash
archinstall
```

**Configuration :**

1. **Language** : English (US) *(langue de l'interface d'installation, pas du systeme)*
2. **Keyboard** : fr (French - AZERTY)
3. **Mirror** : France
4. **Disk** : /dev/nvme0n1 -> btrfs
   - Selectionner **uniquement** votre SSD avec ESPACE (pas la cle USB !)
   - Filesystem : **btrfs** (snapshots, compression, detection d'erreurs)
   - Subvolumes : Yes (utiliser les subvolumes par defaut)
   - Partitionnement cree :
     ```
     /dev/nvme0n1p1    1 GB    EFI System    /boot
     /dev/nvme0n1p2    8 GB    Linux swap    [SWAP]
     /dev/nvme0n1p3    ~GB     Linux fs      / (btrfs)
     ```

   **Packages systeme de base** (installes automatiquement par archinstall) :
   - `base`, `linux`, `linux-firmware` — systeme de base + noyau
   - `amd-ucode` ou `intel-ucode` — microcode CPU (selon processeur)
   - `sof-firmware` — firmware audio SOF
   - `systemd-boot`, `efibootmgr` — bootloader UEFI
   - `sudo` — elevation de privileges

5. **Bootloader** : systemd-boot
6. **Swap** : Yes (8GB)
7. **Hostname** : arch-hyprland
8. **Root password** : [mot de passe fort, 12+ caracteres]
9. **User** : [votre nom, minuscules, pas d'espaces] + sudo : **Yes** *(sans sudo, pas d'admin !)*
10. **Profile** : Desktop -> Hyprland
11. **Audio** : PipeWire
12. **Graphics** : selon votre GPU (AMD / Intel / NVIDIA)
13. **Network** : NetworkManager
14. **Timezone** : Europe/Paris
15. **NTP** : Yes

**Verifier attentivement le resume puis Install !**

Duree : 10-20 minutes selon vitesse Internet et SSD.

### Post-install

Quand demande "Would you like to chroot into the newly created installation?" :

```bash
# Repondre y (yes)

# Dans le chroot :
# fr_FR.UTF-8 est deja decommente par archinstall
# On s'assure juste que la locale et le keymap sont bien definis
echo "LANG=fr_FR.UTF-8" > /etc/locale.conf
echo "KEYMAP=fr" > /etc/vconsole.conf

exit
reboot
```

**Retirer la cle USB quand demande !**

---

## Etape 4 : Premier boot

### Login

```bash
# systemd-boot : selectionner "Arch Linux" et Enter

# Login
arch-hyprland login: [votre nom]
Password: [votre mot de passe]
```

### Configuration initiale

```bash
# Clavier : Hyprland demarre en QWERTY par defaut
# Correction temporaire (la config permanente viendra avec stow)
hyprctl keyword input:kb_layout fr

# WiFi : la connexion de l'installation n'est pas conservee
nmtui
# -> "Activate a connection" -> choisir le reseau -> mot de passe

# Verifier connexion
ping -c 3 archlinux.org

# Git : non inclus dans l'installation de base archinstall
sudo pacman -S --noconfirm git
```

---

## Etape 5 : Installation dotfiles

```bash
# Cloner ce repo (le repo doit etre public, gh n'est pas encore installe)
cd ~
git clone https://github.com/[votre-username]/dotfiles.git
cd dotfiles

# Executer script (NE PAS lancer en sudo, le script gere sudo en interne)
chmod +x install.sh
./install.sh
```

**Le script installe :**
- Tous les paquets (officiels + AUR)
- Plugins Hyprland (hyprexpo, hyprgrass)
- Services (NetworkManager, Bluetooth, Mullvad, Docker, Syncthing)

Duree : 30-45 minutes

---

## Etape 6 : Activer configurations

```bash
# Activer dotfiles (incluant maintenance)
cd ~/dotfiles
stow */

# Verifier liens symboliques crees
ls -la ~/.config/hypr/
# -> hyprland.conf -> ../../dotfiles/hypr/.config/hypr/hyprland.conf

# Telecharger wallpaper
mkdir -p ~/50-59_medias/51_fonds_ecran
wget -O ~/50-59_medias/51_fonds_ecran/wallpaper.jpg "https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=1920&q=80"

# Generer theme
wal -i ~/50-59_medias/51_fonds_ecran/wallpaper.jpg -n
```

---

## Etape 7 : Reboot

```bash
sudo reboot
```

**Au redemarrage :**
- ly (display manager) demarre
- Login graphique
- Hyprland se lance automatiquement

---

## Etape 8 : Activer la maintenance automatique

```bash
# Activer les timers utilisateur (systemd user)
systemctl --user daemon-reload
systemctl --user enable --now daily-note.timer
systemctl --user enable --now daily-task-carryover.timer
systemctl --user enable --now backlog-review.timer
systemctl --user enable --now borg-backup-reminder.timer
systemctl --user enable --now cache-cleanup.timer
systemctl --user enable --now orphan-check.timer
systemctl --user enable --now monthly-review.timer

# Installer et activer le timer systeme pour les snapshots Btrfs
sudo cp ~/.local/bin/btrfs_snapshot.sh /usr/local/bin/
sudo cp /tmp/btrfs-snapshot.service /etc/systemd/system/
sudo cp /tmp/btrfs-snapshot.timer /etc/systemd/system/
sudo systemctl enable --now btrfs-snapshot.timer

# Configurer sudo sans mot de passe pour paccache
sudo cp /tmp/sudoers_maintenance /etc/sudoers.d/maintenance
sudo chmod 440 /etc/sudoers.d/maintenance

# Configurer la passphrase borg
# Creer le fichier et y mettre votre passphrase
touch ~/10-19_personnel/14_securite/.borg_passphrase
chmod 600 ~/10-19_personnel/14_securite/.borg_passphrase
# nano ~/10-19_personnel/14_securite/.borg_passphrase

# Verifier les timers
systemctl --user list-timers --all
```

---

## Verifications post-installation

### Systeme de base

```bash
uname -r                    # Kernel version
pacman -Q | wc -l          # Nombre paquets (~500-600)
df -h                       # Espace disque (~15GB utilises)
free -h                     # RAM (~300MB idle)
hyprctl version            # Version Hyprland
hyprctl monitors           # Ecrans detectes
hyprpm list                # hyprexpo + hyprgrass enabled
```

### Tests keybinds

```bash
SUPER + Return   # Terminal
SUPER + D        # Launcher
SUPER + B        # Brave
SUPER + M        # Monero
SUPER + A        # Overview

# Trackpad
# 3 doigts horizontal -> change workspace
# 4 doigts haut -> overview

# Multi-ecrans
SUPER + ,        # Focus gauche
SUPER + .        # Focus droite
```

### Services

```bash
systemctl status NetworkManager    # Active
systemctl status bluetooth         # Active
systemctl status ly                # Active
systemctl status mullvad-daemon    # Active
systemctl status docker            # Active
systemctl --user status syncthing  # Active
```

### Dotfiles

```bash
ls -la ~/.config/hypr/hyprland.conf   # -> symlink vers ~/dotfiles/
ls ~/.cache/wal/colors-*.conf         # Fichiers pywal generes
cd ~/dotfiles && git status  # Clean working tree
```

### Performance

```bash
free -h                     # RAM ~300MB idle, ~1.5GB usage normal
systemd-analyze             # Boot time ~5-8 secondes
# GPU : observer fluidite animations, doit etre 60 FPS constant
```

---

## Post-installation

### Monero GUI

**Premier lancement :**
- `SUPER + M`
- Creer/Restaurer wallet
- Synchronisation blockchain

---

## Configuration multi-ecrans

Si ecrans externes :

```bash
# Voir configuration actuelle
hyprctl monitors

# Ajuster dans ~/.config/hypr/hyprland.conf si necessaire
# Ou utiliser wdisplays (GUI)
wdisplays
```

---

## Personnalisation

### Changer wallpaper

```bash
# Via script Waybar
# Clic droit sur l'icone palette dans Waybar -> Wallpaper picker

# Ou manuellement
cp [nouveau wallpaper] ~/50-59_medias/51_fonds_ecran/wallpaper.jpg
wal -i ~/50-59_medias/51_fonds_ecran/wallpaper.jpg -n
hyprctl hyprpaper wallpaper ",~/50-59_medias/51_fonds_ecran/wallpaper.jpg"
pkill waybar && waybar &
```

### Changer theme GTK

```bash
# Via GUI
nwg-look

# Ou CLI
gsettings set org.gnome.desktop.interface gtk-theme "Catppuccin-Mocha-Standard-Blue-Dark"
gsettings set org.gnome.desktop.interface gtk-theme "Arc-Dark"
gsettings set org.gnome.desktop.interface gtk-theme "Nordic"
```

---

## Depannage

### Hyprland ne demarre pas

**Symptome :** Ecran noir apres login

```bash
# Voir logs
journalctl -xe | grep -i hyprland

# Logs detailles Hyprland
cat /tmp/hypr/$(ls -t /tmp/hypr/ | head -1)/hyprland.log

# Tester en verbose
Hyprland -v

# Solutions courantes :
# 1. Drivers AMD manquants
sudo pacman -S mesa vulkan-radeon libva-mesa-driver
# Si GPU ancien (pre-GCN / avant 2012) : sudo pacman -S xf86-video-ati

# 2. Recharger config
hyprctl reload

# 3. Reinstaller Hyprland
sudo pacman -S hyprland --overwrite '*'
```

### Waybar ne s'affiche pas

```bash
# Verifier processus
pgrep waybar

# Si pas de resultat -> lancer manuellement
waybar &

# Voir logs avec details
waybar -l debug

# Verifier syntaxe JSON
cat ~/.config/waybar/config | jq .
# Si erreur JSON -> corriger syntaxe
```

### Trackpad ne fonctionne pas

```bash
# Verifier detection du device
libinput list-devices | grep -i touchpad

# Si pas detecte -> installer driver
sudo pacman -S libinput xf86-input-libinput

# Tester events en direct
sudo libinput debug-events

# Verifier config Hyprland
grep -A 10 "touchpad" ~/.config/hypr/hyprland.conf
```

### Multi-ecrans problemes

```bash
# Lister ecrans detectes
hyprctl monitors

# Si ecran manquant :
# 1. Verifier cable bien branche
# 2. Essayer autre port HDMI/DP

# Forcer detection
hyprctl dispatch dpms on

# Config GUI
wdisplays
```

### Pas d'internet

```bash
# Redemarrer NetworkManager
sudo systemctl restart NetworkManager

# WiFi : interface graphique
nmtui

# Verifier connexion
ip addr
ping -c 3 archlinux.org

# DNS problemes
cat /etc/resolv.conf
# Si vide, ajouter :
echo "nameserver 1.1.1.1" | sudo tee /etc/resolv.conf
```

### Audio ne fonctionne pas

```bash
# Verifier PipeWire
systemctl --user status pipewire

# Redemarrer services audio
systemctl --user restart pipewire pipewire-pulse

# Tester sortie audio
pactl list sinks short

# Regler volume manuellement
wpctl set-volume @DEFAULT_AUDIO_SINK@ 50%

# Interface graphique
pavucontrol
```

### Blur/transparence trop lent

```bash
# Reduire blur dans hyprland.conf
# Section decoration > blur
blur {
    size = 5      # Au lieu de 8
    passes = 2    # Au lieu de 3
}

# Appliquer
hyprctl reload
```

### Boot en TTY au lieu de Hyprland

```bash
# Verifier ly (display manager)
systemctl status ly

# Si inactif -> activer
sudo systemctl enable ly
sudo systemctl start ly

# Reboot
sudo reboot
```

### Pywal ne s'applique pas

```bash
# Regenerer les couleurs
wal -i ~/50-59_medias/51_fonds_ecran/wallpaper.jpg -n

# Verifier les fichiers generes
ls ~/.cache/wal/

# Verifier le symlink Waybar
ls -la ~/.config/waybar/colors-waybar.css
# Doit pointer vers ~/.cache/wal/colors-waybar.css

# Si le symlink est casse :
ln -sf ~/.cache/wal/colors-waybar.css ~/.config/waybar/colors-waybar.css

# Recharger tout
hyprctl reload
pkill waybar && waybar &
pkill mako && mako &
```

---

## Optimisations avancees

### Optimiser SSD (TRIM)

```bash
# Verifier TRIM active
sudo systemctl status fstrim.timer

# Activer si necessaire
sudo systemctl enable --now fstrim.timer
```

### Zram (compression RAM)

```bash
sudo pacman -S zram-generator

sudo nano /etc/systemd/zram-generator.conf
# Ajouter :
# [zram0]
# zram-size = ram / 2
# compression-algorithm = zstd

sudo systemctl daemon-reload
sudo systemctl start systemd-zram-setup@zram0.service
```

### Performance GPU AMD

```bash
# Verifier driver
lspci -k | grep -A 3 VGA

# Optimiser driver AMD
sudo nano /etc/modprobe.d/amdgpu.conf
# Ajouter :
# options amdgpu dc=1
```

### Snapshots Btrfs

```bash
# Creer snapshot manuel (avant changements importants)
sudo btrfs subvolume snapshot / /.snapshots/root-$(date +%Y%m%d)
sudo btrfs subvolume snapshot /home /.snapshots/home-$(date +%Y%m%d)

# Lister snapshots
sudo btrfs subvolume list /
```

### Optimiser autostart

L'autostart dans hyprland.conf lance tous les programmes simultanement. Pour ameliorer le temps de demarrage, on peut echelonner :

```bash
# Dans hyprland.conf, au lieu de tout lancer en meme temps :
exec-once = waybar &
exec-once = hyprpaper &
exec-once = sleep 2 && mako &
exec-once = sleep 3 && nm-applet &
exec-once = sleep 3 && blueman-applet &
exec-once = sleep 5 && nwg-dock-hyprland -d -x -i 48 -mb 8 &
```

### Desactiver services inutiles

```bash
# Lister services actifs
systemctl list-unit-files --state=enabled

# Desactiver si pas utilises :
sudo systemctl disable bluetooth  # Si pas de Bluetooth
sudo systemctl disable cups        # Si pas d'imprimante
```

---

## Ressources

- [Arch Wiki](https://wiki.archlinux.org/)
- [Hyprland Wiki](https://wiki.hyprland.org/)
- [Hyprland GitHub](https://github.com/hyprwm/Hyprland)
- [Waybar Wiki](https://github.com/Alexays/Waybar/wiki)
- [r/hyprland](https://reddit.com/r/hyprland)
- [r/unixporn](https://reddit.com/r/unixporn) (ricing)
- [Awesome Hyprland](https://github.com/hyprland-community/awesome-hyprland)
- [Ce repo README](README.md)
- [Documentation detaillee](DOCUMENTATION.md)
- [Explications configs](CONFIG-EXPLAINED.md)
