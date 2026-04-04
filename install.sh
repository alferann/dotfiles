#!/usr/bin/env bash
set -euo pipefail
# ============================================
# INSTALLATION ARCH + HYPRLAND
# Script automatique complet
# ============================================

if [ "$EUID" -eq 0 ]; then
    echo "[ERR] Ne pas lancer ce script en sudo/root."
    echo "      Le script gere sudo en interne la ou necessaire."
    exit 1
fi

# Ask for sudo password once and keep it alive for the entire script
sudo -v
while true; do sudo -n true; sleep 60; done 2>/dev/null &
SUDO_KEEPALIVE_PID=$!
trap 'kill $SUDO_KEEPALIVE_PID 2>/dev/null' EXIT

ERRORS=()

run_step() {
    local step_name="$1"
    shift
    if ! "$@"; then
        ERRORS+=("$step_name")
        echo ""
        echo "  [WARN] Echec: $step_name (on continue...)"
        echo ""
    fi
}

echo ""
echo "Installation Arch + Hyprland"
echo "======================================"
echo ""
read -p "Continuer ? [Y/n] " -n 1 -r
echo
[[ ! $REPLY =~ ^[Yy]$ ]] && [[ -n $REPLY ]] && exit 1

# ============================================
# [1/9] MISE A JOUR
# ============================================
echo ""
echo "[1/9] Mise a jour systeme..."
run_step "Mise a jour pacman" sudo pacman -Syu --noconfirm

# ============================================
# [2/9] PAQUETS OFFICIELS
# ============================================
echo ""
echo "[2/9] Paquets officiels..."
run_step "Paquets officiels" sudo pacman -S --needed --noconfirm \
    hyprland hyprpaper hyprlock hypridle hyprpolkitagent hyprland-qt-support \
    xdg-desktop-portal-hyprland xdg-desktop-portal-gtk \
    waybar wofi mako \
    kitty bash starship tmux \
    pipewire pipewire-alsa pipewire-pulse pipewire-jack wireplumber pavucontrol \
    gst-plugin-pipewire libpulse \
    networkmanager network-manager-applet wpa_supplicant \
    bluez bluez-utils blueman openssh \
    nautilus gvfs gvfs-mtp gvfs-smb file-roller \
    telegram-desktop gimp xournalpp mpv imv \
    btop htop fastfetch brightnessctl \
    git base-devel stow docker docker-compose cmake cpio \
    github-cli typst uv meson ninja \
    vulkan-radeon xf86-video-amdgpu xorg-server \
    qt5-wayland qt6-wayland uwsm \
    smartmontools power-profiles-daemon zram-generator \
    btrfs-progs pacman-contrib borg syncthing \
    grim slurp \
    ttf-cascadia-code-nerd ttf-jetbrains-mono-nerd ttf-inconsolata-nerd \
    noto-fonts noto-fonts-emoji ttf-font-awesome woff2-font-awesome \
    inter-font \
    papirus-icon-theme capitaine-cursors \
    python-pywal python-openpyxl imagemagick gammastep ghostscript \
    keepassxc \
    unzip 7zip wget curl tree less nano micro ufw \
    wdisplays wtype playerctl yad zenity

# Hyprland may reload during package install and reset keyboard to us
hyprctl keyword input:kb_layout fr 2>/dev/null || true

# ============================================
# [3/9] YAY (AUR helper)
# ============================================
echo ""
echo "[3/9] Installation yay..."
if ! command -v yay &> /dev/null; then
    (
        cd /tmp
        rm -rf yay
        git clone https://aur.archlinux.org/yay.git
        cd yay
        makepkg -si --noconfirm
    ) || ERRORS+=("Installation yay")
fi

# ============================================
# [4/9] PAQUETS AUR
# ============================================
echo ""
echo "[4/9] Paquets AUR..."
AUR_PACKAGES=(
    ly sddm brave-bin vesktop visual-studio-code-bin
    github-desktop-bin mullvad-vpn-bin bitwarden-bin
    monero-gui obsidian onlyoffice-bin
    hyprpicker hyprshot
    nwg-look swayosd-git superproductivity-bin
    catppuccin-gtk-theme-mocha
    claude-code-stable ledger-udev wpgtk ttf-segoe-ui-variable
)
for pkg in "${AUR_PACKAGES[@]}"; do
    echo "  -> $pkg"
    if ! yay -S --needed --noconfirm "$pkg" 2>&1 | tail -1; then
        ERRORS+=("AUR: $pkg")
        echo "  [WARN] Echec installation $pkg"
    fi
done

# ============================================
# [5/9] PLUGINS HYPRLAND
# ============================================
echo ""
echo "[5/9] Plugins Hyprland..."
if command -v hyprpm &> /dev/null; then
    # hyprpm ne doit pas etre lance en root
    run_step "hyprpm update" hyprpm update
    run_step "hyprpm add hyprland-plugins" hyprpm add https://github.com/hyprwm/hyprland-plugins
    run_step "hyprpm enable hyprexpo" hyprpm enable hyprexpo
    # hyprscrolling is built into Hyprland core since v0.54
    # hyprgrass is incompatible with Hyprland >= 0.45
else
    echo "  [WARN] hyprpm non disponible, plugins ignores"
    ERRORS+=("hyprpm non disponible")
fi

# ============================================
# [6/9] SERVICES
# ============================================
echo ""
echo "[6/9] Services..."
run_step "Enable NetworkManager" sudo systemctl enable --now NetworkManager
run_step "Enable bluetooth" sudo systemctl enable --now bluetooth
run_step "Enable docker" sudo systemctl enable docker
run_step "Enable mullvad" sudo systemctl enable --now mullvad-daemon
run_step "Enable ufw" sudo ufw enable
run_step "Enable syncthing" systemctl --user enable --now syncthing
run_step "Ajout groupes user" sudo usermod -aG docker,video "$USER"

# ============================================
# [7/9] DOSSIERS
# ============================================
echo ""
echo "[7/9] Dossiers..."
mkdir -p ~/50-59_medias/51_fonds_ecran

# ============================================
# [8/9] DOTFILES (stow + pywal)
# ============================================
echo ""
echo "[8/9] Dotfiles et theme initial..."
cd ~/dotfiles
run_step "GNU Stow" stow */
run_step "Pywal theme initial" wal --theme base16-mocha -n -e
ln -sf ~/.cache/wal/colors-waybar.css ~/.config/waybar/colors-waybar.css

# ============================================
# [9/9] DISPLAY MANAGER
# ============================================
echo ""
echo "[9/9] Activation display manager..."
# ly est installe via archinstall, on verifie juste qu'il est active
if systemctl is-enabled ly &> /dev/null; then
    echo "  ly deja active"
else
    run_step "Enable ly" sudo systemctl enable ly
fi

# ============================================
# RAPPORT
# ============================================
echo ""
echo "======================================"
if [ ${#ERRORS[@]} -eq 0 ]; then
    echo "INSTALLATION TERMINEE SANS ERREUR"
else
    echo "INSTALLATION TERMINEE AVEC ${#ERRORS[@]} AVERTISSEMENT(S) :"
    for err in "${ERRORS[@]}"; do
        echo "  - $err"
    done
fi
echo "======================================"
echo ""
echo "PROCHAINES ETAPES :"
echo "  1. Telecharger un wallpaper dans ~/50-59_medias/51_fonds_ecran/"
echo "  2. wal -i ~/50-59_medias/51_fonds_ecran/wallpaper.jpg"
echo "  3. sudo reboot"
echo ""
echo "POST-INSTALLATION (apres reboot) :"
echo "  - Voir INSTALL.md pour le guide complet post-installation"
echo ""
