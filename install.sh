#!/bin/bash
# ============================================
# INSTALLATION ARCH + HYPRLAND
# Script automatique complet
# ============================================

set -e

echo "🚀 Installation Arch + Hyprland"
echo "======================================"
echo ""
read -p "Continuer ? [Y/n] " -n 1 -r
echo
[[ ! $REPLY =~ ^[Yy]$ ]] && [[ ! -z $REPLY ]] && exit 1

# ============================================
# MISE À JOUR
# ============================================
echo ""
echo "📦 [1/7] Mise à jour..."
sudo pacman -Syu --noconfirm

# ============================================
# PAQUETS OFFICIELS
# ============================================
echo ""
echo "📦 [2/7] Paquets officiels..."
sudo pacman -S --needed --noconfirm \
    hyprland hyprpaper hyprlock hypridle \
    xdg-desktop-portal-hyprland \
    waybar wofi mako \
    kitty bash starship \
    pipewire pipewire-alsa pipewire-pulse wireplumber pavucontrol \
    networkmanager network-manager-applet \
    bluez bluez-utils blueman openssh \
    nautilus gvfs gvfs-mtp gvfs-smb file-roller \
    firefox telegram-desktop gimp freecad xournalpp libreoffice-fresh vlc \
    btop micro fastfetch brightnessctl \
    git base-devel stow docker \
    ttf-cascadia-code-nerd ttf-jetbrains-mono-nerd \
    noto-fonts noto-fonts-emoji ttf-font-awesome \
    arc-gtk-theme papirus-icon-theme capitaine-cursors \
    python-pywal imagemagick gammastep \
    unzip p7zip wget curl tree ufw wdisplays playerctl zenity

# ============================================
# YAY
# ============================================
echo ""
echo "🔧 [3/7] Installation yay..."
if ! command -v yay &> /dev/null; then
    cd /tmp
    git clone https://aur.archlinux.org/yay.git
    cd yay
    makepkg -si --noconfirm
    cd ~
    rm -rf /tmp/yay
fi

# ============================================
# PAQUETS AUR
# ============================================
echo ""
echo "🌟 [4/7] Paquets AUR..."
yay -S --needed --noconfirm \
    ly brave-bin vesktop visual-studio-code-bin \
    github-desktop-bin mullvad-vpn-bin bitwarden-bin \
    monero-gui \
    nerd-dictation hyprpicker hyprshot hyprkeys \
    nwg-dock-hyprland nwg-look \
    catppuccin-gtk-theme-mocha nordic-theme-git \
    ollama hyprpolkitagent hyprland-qt-support

# ============================================
# PLUGINS HYPRLAND
# ============================================
echo ""
echo "🔌 [5/7] Plugins Hyprland..."
hyprpm add https://github.com/hyprwm/hyprland-plugins
hyprpm enable hyprexpo
hyprpm add https://github.com/horriblename/hyprgrass
hyprpm enable hyprgrass

# ============================================
# SERVICES
# ============================================
echo ""
echo "⚙️ [6/7] Services..."
sudo systemctl enable NetworkManager bluetooth ly docker
sudo systemctl enable --now ollama mullvad-daemon
sudo ufw enable
sudo ufw allow 3000/tcp
sudo usermod -aG docker,video "$USER"

# ============================================
# DOSSIERS
# ============================================
echo ""
echo "📁 [7/7] Dossiers..."
mkdir -p ~/Notes ~/Pictures

echo ""
echo "✅ =========================================="
echo "✅ INSTALLATION TERMINÉE !"
echo "✅ =========================================="
echo ""
echo "📋 PROCHAINES ÉTAPES :"
echo "  1. cd ~/archlinux_hyprland_dotfiles"
echo "  2. stow */"
echo "  3. Télécharger wallpaper dans ~/Pictures/wallpaper.jpg"
echo "  4. wal -i ~/Pictures/wallpaper.jpg -n"
echo "  5. sudo reboot"
echo ""
