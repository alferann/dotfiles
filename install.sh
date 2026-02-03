#!/bin/bash
# ============================================
# INSTALLATION ARCH + HYPRLAND
# Script automatique complet
# ============================================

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
    kitty bash starship \
    pipewire pipewire-alsa pipewire-pulse wireplumber pavucontrol \
    networkmanager network-manager-applet \
    bluez bluez-utils blueman openssh \
    nautilus gvfs gvfs-mtp gvfs-smb file-roller \
    firefox telegram-desktop gimp freecad xournalpp libreoffice-fresh vlc \
    btop micro fastfetch brightnessctl \
    git base-devel stow docker cmake cpio \
    ttf-cascadia-code-nerd ttf-jetbrains-mono-nerd \
    noto-fonts noto-fonts-emoji ttf-font-awesome \
    papirus-icon-theme capitaine-cursors \
    python-pywal imagemagick gammastep \
    unzip p7zip wget curl tree ufw wdisplays playerctl zenity less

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
    ly brave-bin vesktop visual-studio-code-bin
    github-desktop-bin mullvad-vpn-bin bitwarden-bin
    monero-gui
    nerd-dictation-git hyprpicker hyprshot hyprkeys
    nwg-dock-hyprland nwg-look
    catppuccin-gtk-theme-mocha nordic-theme-git arc-gtk-theme
    ollama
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
    run_step "hyprpm update" hyprpm update
    run_step "hyprpm add hyprland-plugins" hyprpm add https://github.com/hyprwm/hyprland-plugins
    run_step "hyprpm enable hyprexpo" hyprpm enable hyprexpo
    run_step "hyprpm add hyprgrass" hyprpm add https://github.com/horriblename/hyprgrass
    run_step "hyprpm enable hyprgrass" hyprpm enable hyprgrass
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
run_step "Enable ollama" sudo systemctl enable --now ollama
run_step "Enable mullvad" sudo systemctl enable --now mullvad-daemon
run_step "Enable ufw" sudo ufw enable
run_step "UFW allow 3000" sudo ufw allow 3000/tcp comment "Open WebUI"
run_step "Ajout groupes user" sudo usermod -aG docker,video "$USER"

# ============================================
# [7/9] DOSSIERS
# ============================================
echo ""
echo "[7/9] Dossiers..."
mkdir -p ~/Notes ~/Pictures

# ============================================
# [8/9] DOTFILES (stow + pywal)
# ============================================
echo ""
echo "[8/9] Dotfiles et theme initial..."
cd ~/archlinux_hyprland_dotfiles
run_step "GNU Stow" stow */
run_step "Pywal theme initial" wal --theme base16-mocha -n -e
ln -sf ~/.cache/wal/colors-waybar.css ~/.config/waybar/colors-waybar.css

# ============================================
# [9/9] DISPLAY MANAGER
# ============================================
echo ""
echo "[9/9] Activation display manager..."
run_step "Enable ly" sudo systemctl enable ly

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
echo "  1. Telecharger un wallpaper dans ~/Pictures/"
echo "  2. wal -i ~/Pictures/wallpaper.jpg"
echo "  3. sudo reboot"
echo ""
echo "POST-INSTALLATION (apres reboot) :"
echo "  - Open WebUI : docker run -d -p 3000:8080 -v open-webui:/app/backend/data --name open-webui --restart always ghcr.io/open-webui/open-webui:main"
echo "  - Ollama : ollama pull llama3.2"
echo "  - Voir INSTALL.md pour le guide complet post-installation"
echo ""
