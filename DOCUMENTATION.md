# Documentation complete -- Arch Linux + Hyprland Dotfiles

> Guide detaille pour debutant. Ce document couvre l'ensemble de la configuration :
> paquets installes, raccourcis clavier, architecture des fichiers, systeme de couleurs
> dynamique avec Pywal, modules Waybar, et pistes d'amelioration.

---

## Table des matieres

1. [Paquets installes](#1-paquets-installes)
2. [Raccourcis clavier](#2-raccourcis-clavier)
3. [Architecture des fichiers](#3-architecture-des-fichiers)
4. [Systeme de couleurs (Pywal)](#4-systeme-de-couleurs-pywal)
5. [Modules Waybar](#5-modules-waybar)
6. [Gestion de l'inactivite et ecran de verrouillage](#6-gestion-de-linactivite-et-ecran-de-verrouillage)
7. [Axes d'amelioration](#7-axes-damelioration)
8. [Maintenance et backup](#8-maintenance-et-backup)
9. [Commandes utiles](#9-commandes-utiles)

---

## 1. Paquets installes

Le script `install.sh` installe automatiquement tous les paquets necessaires. Voici la
liste complete, organisee par categorie, avec une description de chaque paquet.

### 1.1 Ecosysteme Hyprland (compositeur Wayland)

| Paquet | Description |
|--------|-------------|
| `hyprland` | Le compositeur de fenetres Wayland. C'est le coeur du bureau : il gere l'affichage des fenetres, les animations, le tiling (disposition automatique des fenetres). Equivalent de i3 ou Sway, mais plus moderne. |
| `hyprpaper` | Gestionnaire de fond d'ecran pour Hyprland. Il affiche le wallpaper sur tous vos ecrans. |
| `hyprlock` | Ecran de verrouillage (lock screen). Quand vous verrouillez votre session, c'est lui qui affiche l'ecran avec l'heure et le champ de mot de passe. |
| `hypridle` | Gestionnaire d'inactivite. Il detecte quand vous n'utilisez plus l'ordinateur et enchaine des actions : baisser la luminosite, verrouiller, eteindre les ecrans. |
| `hyprpolkitagent` | Agent d'authentification graphique. Quand une application a besoin des droits administrateur (sudo), il affiche une fenetre pour entrer le mot de passe. |
| `hyprland-qt-support` | Support des applications Qt (KDE) sous Hyprland. Assure que les applications Qt s'affichent correctement dans l'environnement Wayland. |
| `xdg-desktop-portal-hyprland` | Portail de bureau pour Hyprland. Permet aux applications (notamment Flatpak) de communiquer avec le systeme : partage d'ecran, selection de fichiers, etc. |
| `xdg-desktop-portal-gtk` | Portail de bureau GTK. Complement du portail Hyprland, fournit les dialogues de fichiers GTK et autres fonctionnalites desktop. |

### 1.2 Barre, lanceur et notifications

| Paquet | Description |
|--------|-------------|
| `waybar` | Barre de statut en haut de l'ecran. Affiche l'heure, les workspaces, la batterie, le reseau, la RAM, etc. Entierement personnalisable en JSON et CSS. |
| `wofi` | Lanceur d'applications (equivalent de Rofi pour Wayland). Appuyez sur SUPER+D pour chercher et lancer n'importe quelle application. Sert aussi de menu dans les scripts (power menu, dashboard). |
| `mako` | Daemon de notifications. Affiche les notifications systeme (nouveau message, changement de wallpaper, etc.) sous forme de bulles en haut a droite. |

### 1.3 Terminal et shell

| Paquet | Description |
|--------|-------------|
| `kitty` | Emulateur de terminal rapide, base sur le GPU. C'est votre terminal principal (SUPER+Return pour l'ouvrir). Supporte les onglets, les ligatures de polices, et la transparence. |
| `bash` | Le shell (interpreteur de commandes) par defaut. C'est lui qui execute vos commandes dans le terminal. |
| `starship` | Prompt de terminal personnalisable. Remplace le prompt par defaut par un affichage plus riche montrant le dossier courant, la branche Git, le langage de programmation, etc. |

### 1.4 Audio

| Paquet | Description |
|--------|-------------|
| `pipewire` | Serveur audio/video moderne. Remplace PulseAudio et JACK. Gere tout le son de votre systeme avec une faible latence. |
| `pipewire-alsa` | Plugin pour la compatibilite avec ALSA (le systeme audio bas niveau de Linux). Permet aux anciennes applications ALSA d'utiliser PipeWire. |
| `pipewire-pulse` | Plugin pour la compatibilite avec PulseAudio. Les applications qui utilisent PulseAudio fonctionneront via PipeWire de maniere transparente. |
| `wireplumber` | Gestionnaire de session pour PipeWire. Il gere automatiquement les connexions audio (quel son va vers quelle sortie). |
| `pavucontrol` | Interface graphique pour controler le volume. Permet de regler le volume par application, choisir les peripheriques d'entree/sortie. |
| `playerctl` | Outil en ligne de commande pour controler les lecteurs multimedia. Utilise par Waybar pour afficher et controler la musique en cours. |

### 1.5 Reseau et connectivite

| Paquet | Description |
|--------|-------------|
| `networkmanager` | Gestionnaire de connexions reseau. Gere automatiquement le WiFi, l'Ethernet, et les connexions VPN. |
| `network-manager-applet` | Icone dans la barre systeme pour gerer rapidement les connexions WiFi. Clic droit pour acceder aux parametres reseau. |
| `bluez` | Stack Bluetooth pour Linux. Fournit les drivers et le support materiel Bluetooth. |
| `bluez-utils` | Outils en ligne de commande pour le Bluetooth (`bluetoothctl`). Permet de scanner, appairer et connecter des peripheriques Bluetooth. |
| `blueman` | Gestionnaire Bluetooth graphique. Icone dans la barre systeme avec un menu pour gerer facilement vos peripheriques Bluetooth. |
| `openssh` | Client et serveur SSH. Permet de se connecter a distance a d'autres machines de maniere securisee. |

### 1.6 Gestionnaire de fichiers

| Paquet | Description |
|--------|-------------|
| `nautilus` | Gestionnaire de fichiers graphique de GNOME (aussi appele "Fichiers"). Simple et intuitif, lance avec SUPER+E. |
| `gvfs` | Systeme de fichiers virtuel GNOME. Permet a Nautilus d'acceder aux partages reseau, aux cles USB, etc. |
| `gvfs-mtp` | Support MTP pour GVFS. Permet de naviguer dans les fichiers de votre telephone Android via USB. |
| `gvfs-smb` | Support SMB/CIFS pour GVFS. Permet d'acceder aux partages reseau Windows/Samba depuis Nautilus. |
| `file-roller` | Gestionnaire d'archives graphique. Permet de creer et extraire des archives ZIP, tar.gz, 7z, etc. |

### 1.7 Applications

| Paquet | Description |
|--------|-------------|
| `firefox` | Navigateur web libre et respectueux de la vie privee. Navigateur secondaire dans cette configuration (le principal est Brave). |
| `telegram-desktop` | Client de messagerie Telegram. Application de chat, groupes, et canaux. |
| `gimp` | Editeur d'images avance (equivalent libre de Photoshop). Permet la retouche photo, le dessin, la creation graphique. |
| `freecad` | Logiciel de CAO 3D parametrique. Pour la modelisation 3D, l'ingenierie, et l'impression 3D. |
| `xournalpp` | Application de prise de notes manuscrites et d'annotation de PDF. Ideal avec un stylet ou un ecran tactile. |
| `libreoffice-fresh` | Suite bureautique complete (traitement de texte, tableur, presentations). Equivalent libre de Microsoft Office, version la plus recente. |
| `vlc` | Lecteur multimedia universel. Lit pratiquement tous les formats audio et video existants. |

### 1.8 Outils systeme

| Paquet | Description |
|--------|-------------|
| `btop` | Moniteur systeme dans le terminal. Affiche l'utilisation CPU, RAM, disque, reseau avec une interface coloree. Bien plus joli que `top` ou `htop`. |
| `micro` | Editeur de texte dans le terminal, simple et moderne. Utilise les raccourcis habituels (Ctrl+S pour sauvegarder, Ctrl+Q pour quitter). Plus intuitif que vim ou nano. |
| `fastfetch` | Affiche les informations systeme de maniere esthetique dans le terminal (OS, noyau, RAM, GPU, etc.). |
| `brightnessctl` | Controle de la luminosite de l'ecran en ligne de commande. Utilise par les touches de luminosite du clavier. |
| `wdisplays` | Interface graphique pour configurer les ecrans (resolution, position, orientation). L'equivalent de "Parametres d'affichage" sous Linux Wayland. |
| `wtype` | Simulateur de saisie clavier et souris pour Wayland. Equivalent de xdotool pour X11. Utilise notamment par Vocalinux pour injecter le texte dicte dans les applications Wayland. |
| `zenity` | Outil pour creer des dialogues graphiques simples depuis des scripts bash. Utilise par le script de selection de wallpaper. |

### 1.9 Outils de developpement

| Paquet | Description |
|--------|-------------|
| `git` | Systeme de controle de version. Indispensable pour gerer le code source, cloner des depots, et suivre les modifications. |
| `base-devel` | Meta-paquet contenant les outils de compilation (gcc, make, etc.). Necessaire pour compiler des paquets depuis l'AUR. |
| `stow` | Gestionnaire de liens symboliques (symlinks). Utilise pour deployer les dotfiles : chaque dossier du repo correspond a un programme, et `stow` cree les liens au bon endroit dans `~/.config/`. |
| `docker` | Plateforme de conteneurisation. Permet d'executer des applications dans des environnements isoles (conteneurs). |
| `cmake` | Systeme de build multiplateforme. Utilise pour compiler de nombreux projets C/C++. Necessaire pour certains paquets AUR. |
| `cpio` | Outil d'archivage. Utilise par certains processus de build et d'installation. |

### 1.10 Polices de caracteres

| Paquet | Description |
|--------|-------------|
| `ttf-cascadia-code-nerd` | Police Cascadia Code avec les icones Nerd Fonts. C'est la police principale du terminal (kitty) et de Waybar. Les Nerd Fonts ajoutent des centaines d'icones utilisables dans le terminal. |
| `ttf-jetbrains-mono-nerd` | Police JetBrains Mono avec Nerd Fonts. Utilisee pour l'ecran de verrouillage (hyprlock). Excellente lisibilite pour le code. |
| `noto-fonts` | Police Google Noto. Couvre la quasi-totalite des caracteres Unicode pour eviter les caracteres manquants (carres vides). |
| `noto-fonts-emoji` | Emojis Google Noto. Permet d'afficher les emojis dans les applications, le terminal, et Waybar. |
| `ttf-font-awesome` | Collection d'icones Font Awesome. Utilisees dans Waybar et d'autres interfaces pour les icones de reseau, batterie, etc. |

### 1.11 Themes et apparence

| Paquet | Description |
|--------|-------------|
| `papirus-icon-theme` | Theme d'icones Papirus. Des icones modernes et coherentes pour le gestionnaire de fichiers et les applications. La variante Dark est utilisee. |
| `capitaine-cursors` | Theme de curseur de souris elegant, inspire de macOS. |
| `python-pywal` | Generateur de palettes de couleurs a partir d'une image. Analyse votre wallpaper et cree un theme de couleurs assorti pour tout le systeme (terminal, Waybar, Hyprland, notifications). |
| `imagemagick` | Suite d'outils pour manipuler les images en ligne de commande. Utilise par Pywal pour analyser les couleurs du wallpaper. |
| `gammastep` | Filtre de lumiere bleue automatique. Rend l'ecran plus chaud (orange) le soir pour reduire la fatigue oculaire. Configure pour la localisation de Bordeaux. |

### 1.12 Utilitaires divers

| Paquet | Description |
|--------|-------------|
| `unzip` | Outil pour extraire les fichiers ZIP. |
| `p7zip` | Outil pour les archives 7z. Support de nombreux formats de compression. |
| `wget` | Telechargement de fichiers depuis le web en ligne de commande. |
| `curl` | Transfert de donnees depuis/vers des serveurs. Plus polyvalent que wget, utilise aussi dans les scripts. |
| `tree` | Affiche l'arborescence des dossiers dans le terminal sous forme d'arbre. Utile pour visualiser la structure d'un projet. |
| `ufw` | Pare-feu simplifie (Uncomplicated Firewall). Interface simple pour configurer le firewall Linux (iptables). Le script active le pare-feu et ouvre le port 3000 (utilise par Ollama). |

### 1.13 Paquets AUR (Arch User Repository)

L'AUR est un depot communautaire. Ces paquets ne sont pas dans les depots officiels mais
sont maintenus par la communaute. Ils sont installes via `yay`, un assistant AUR.

| Paquet | Description |
|--------|-------------|
| `yay` | Assistant AUR. Fonctionne comme `pacman` mais peut aussi installer les paquets de l'AUR. Exemple : `yay -S nom-du-paquet`. |
| `ly` | Display manager (ecran de connexion) minimaliste en mode texte. C'est l'ecran que vous voyez au demarrage pour entrer votre mot de passe avant d'arriver sur le bureau. |
| `brave-bin` | Navigateur web base sur Chromium, avec bloqueur de pubs et trackers integre. Navigateur principal dans cette configuration (SUPER+B). |
| `vesktop` | Client Discord alternatif avec support natif Wayland et partage d'ecran. Mieux integre que le Discord officiel sous Linux. |
| `visual-studio-code-bin` | Editeur de code Microsoft VS Code. Environnement de developpement complet avec extensions, terminal integre, et debogueur. Lance avec SUPER+C. |
| `github-desktop-bin` | Client GitHub graphique. Simplifie les operations Git (commit, push, pull, branches) avec une interface visuelle. |
| `mullvad-vpn-bin` | Client VPN Mullvad. Service VPN axe sur la vie privee, sans compte utilisateur. L'icone dans Waybar indique si le VPN est actif. |
| `bitwarden-bin` | Gestionnaire de mots de passe. Stocke et genere des mots de passe forts de maniere securisee. |
| `monero-gui` | Portefeuille Monero avec interface graphique. Monero est une cryptomonnaie axee sur la confidentialite. Lance avec SUPER+M, assigne au workspace 2. |
| `vocalinux` | Dictee vocale (speech-to-text) pour Linux. Reconnaissance vocale en francais avec support natif Wayland. Installe via le script officiel (pas un paquet AUR). |
| `hyprpicker` | Pipette de couleurs pour Hyprland. Cliquez n'importe ou sur l'ecran pour copier la couleur du pixel dans le presse-papiers. Lance avec SUPER+SHIFT+C. |
| `hyprshot` | Outil de capture d'ecran pour Hyprland. Supporte la capture de region, de fenetre, ou d'ecran entier. |
| `hyprkeys` | Affiche la liste des raccourcis clavier Hyprland. Utile pour decouvrir ou se rappeler les keybindings. Lance avec SUPER+K. |
| `nwg-dock-hyprland` | Dock d'applications en bas de l'ecran, style macOS. Affiche les applications favorites et les fenetres ouvertes. |
| `nwg-look` | Outil pour configurer l'apparence GTK (themes, icones, curseurs, polices). Equivalent de `lxappearance` pour Wayland. |
| `catppuccin-gtk-theme-mocha` | Theme GTK Catppuccin Mocha. Theme sombre et colore pour les applications GTK. |
| `nordic-theme-git` | Theme GTK Nordic. Theme sombre inspire des couleurs nordiques. |
| `arc-gtk-theme` | Theme GTK Arc. Theme moderne et elegant. C'est le theme GTK actif par defaut dans cette configuration (Arc-Dark). |
| `ollama` | Moteur d'inference IA local. Permet d'executer des modeles de langage (LLM) comme Llama, Mistral, etc. directement sur votre machine, sans connexion internet. L'interface web est accessible sur le port 3000 (SUPER+I). |

### 1.14 Plugins Hyprland

| Plugin | Description |
|--------|-------------|
| `hyprexpo` | Vue d'ensemble des workspaces, style "Expose" de macOS. Affiche tous les workspaces en miniature pour naviguer visuellement. Active avec SUPER+A ou SUPER+TAB, ou avec un geste a 4 doigts sur le trackpad. |

---

## 2. Raccourcis clavier

La touche principale est **SUPER** (la touche Windows/Command sur votre clavier).
Tous les raccourcis sont definis dans `hyprland.conf`.

**Lexique** : `bind` = appui simple, `binde` = appui repete (maintenir la touche),
`bindm` = action avec la souris.

### 2.1 Lancement d'applications

| Raccourci | Action | Description |
|-----------|--------|-------------|
| `SUPER + Return` | Ouvrir kitty | Lance un nouveau terminal |
| `SUPER + B` | Ouvrir Brave | Lance le navigateur web principal |
| `SUPER + E` | Ouvrir Nautilus | Lance le gestionnaire de fichiers |
| `SUPER + D` | Ouvrir Wofi | Lance le menu de recherche d'applications (avec icones). Tapez le nom de l'app et appuyez sur Entree. |
| `SUPER + C` | Ouvrir VS Code | Lance l'editeur de code |
| `SUPER + V` | Ouvrir Vesktop | Lance le client Discord (Vesktop) |
| `SUPER + M` | Ouvrir Monero GUI | Lance le portefeuille Monero |
| `SUPER + N` | Ouvrir Obsidian | Lance l'application de notes |

### 2.2 Gestion des fenetres

| Raccourci | Action | Description |
|-----------|--------|-------------|
| `SUPER + Q` | Fermer la fenetre | Ferme la fenetre active (equivalent de Alt+F4) |
| `SUPER + F` | Plein ecran | Bascule la fenetre active en plein ecran |
| `SUPER + T` | Fenetre flottante | Bascule entre le mode tiling (automatique) et flottant (libre). En mode flottant, vous pouvez deplacer et redimensionner la fenetre librement. |
| `SUPER + SHIFT + M` | Quitter Hyprland | Ferme completement la session Hyprland. Attention : toutes les applications seront fermees ! |
| `SUPER + L` | Verrouiller | Verrouille l'ecran avec hyprlock. Vous devrez entrer votre mot de passe pour revenir. |

### 2.3 Utilitaires

| Raccourci | Action | Description |
|-----------|--------|-------------|
| `SUPER + K` | Hyprkeys | Affiche la liste de tous les raccourcis clavier configures |
| `SUPER + I` | Ollama Web | Ouvre l'interface web d'Ollama (IA locale) dans Brave sur `localhost:3000` |
| `SUPER + SHIFT + C` | Pipette couleur | Active la pipette : cliquez sur n'importe quel pixel pour copier sa couleur dans le presse-papiers |
| `SUPER + ALT + C` | Claude Code Cheat Sheet | Affiche la cheat sheet Claude Code (skills, MCPs, agents, hooks) dans un popup yad |

### 2.4 Dictee vocale (Speech-to-text)

| Raccourci | Action | Description |
|-----------|--------|-------------|
| `SUPER + S` | Commencer la dictee | Demarre la reconnaissance vocale en francais. Parlez dans votre micro, le texte sera tape automatiquement. |
| `SUPER + SHIFT + S` | Arreter la dictee | Stoppe la reconnaissance vocale |

### 2.5 Captures d'ecran

| Raccourci | Action | Description |
|-----------|--------|-------------|
| `Print` (Impr ecran) | Capture de region | Selectionnez une zone de l'ecran avec la souris. La capture est copiee dans le presse-papiers et sauvegardee. |
| `SHIFT + Print` | Capture de fenetre | Capture la fenetre active entiere |
| `SUPER + Print` | Capture d'ecran complet | Capture l'ecran entier |

### 2.6 Touches multimedia

| Raccourci | Action | Description |
|-----------|--------|-------------|
| `Volume +` (touche clavier) | Augmenter le volume | Via SwayOSD (affichage visuel a l'ecran) |
| `Volume -` (touche clavier) | Baisser le volume | Via SwayOSD (affichage visuel a l'ecran) |
| `Mute` (touche clavier) | Couper le son | Active/desactive la sourdine via SwayOSD |
| `Luminosite +` (touche clavier) | Augmenter luminosite | Via SwayOSD (affichage visuel a l'ecran) |
| `Luminosite -` (touche clavier) | Baisser luminosite | Via SwayOSD (affichage visuel a l'ecran) |
| `Play/Pause` (touche clavier) | Lecture/Pause | Via playerctl |
| `Next/Prev` (touche clavier) | Piste suivante/precedente | Via playerctl |
| `Eclairage clavier +/-` | Luminosite clavier | Via SwayOSD (si supporte par le materiel) |

### 2.7 Workspaces (espaces de travail)

Les workspaces sont des bureaux virtuels. Imaginez plusieurs ecrans superposes entre
lesquels vous pouvez basculer instantanement. Chaque workspace peut contenir differentes
fenetres.

6 workspaces persistants (1-6) + 1 dynamique (9), affiches comme des points (●) dans Waybar.
Les workspaces sont repartis sur 3 ecrans en bande glissante circulaire. Certaines applications
s'ouvrent automatiquement sur un workspace dedie via les window rules dans `conf.d/windowrules.conf`.

| Raccourci | Action | Description |
|-----------|--------|-------------|
| `SUPER + 1` a `SUPER + 6` | Aller au workspace 1-6 | Bascule vers le workspace correspondant |
| `SUPER + 9` | Aller au workspace 9 | Bascule vers le workspace 9 (monitoring) |
| `SUPER + SHIFT + 1` a `SUPER + SHIFT + 6` | Deplacer vers workspace 1-6 | Deplace la fenetre active vers le workspace choisi |
| `SUPER + SHIFT + 9` | Deplacer vers workspace 9 | Deplace la fenetre active vers le workspace 9 |
| `SUPER + molette souris` | Workspace suivant/precedent | Faites defiler la molette pour naviguer entre les workspaces |
| `SUPER + ALT + droite/gauche` | Workspace suivant/precedent | Navigation au clavier entre les workspaces adjacents |
| `SUPER + SHIFT + ALT + droite/gauche` | Deplacer fenetre au workspace suivant/precedent | Envoie la fenetre active au workspace voisin |

### 2.8 Vue d'ensemble (Overview)

| Raccourci | Action | Description |
|-----------|--------|-------------|
| `SUPER + A` | Vue d'ensemble | Affiche tous les workspaces en miniature (plugin hyprexpo). Cliquez sur un workspace pour y acceder. |
| `SUPER + ALT + ↑/↓` | Vue d'ensemble | Meme fonction que SUPER+A (raccourci alternatif) |
| Geste 4 doigts sur trackpad | Vue d'ensemble | Balayez avec 4 doigts sur le trackpad pour activer la vue d'ensemble |

### 2.9 Navigation entre fenetres

| Raccourci | Action | Description |
|-----------|--------|-------------|
| `SUPER + fleche gauche` | Focus a gauche | Deplace le focus vers la fenetre de gauche |
| `SUPER + fleche droite` | Focus a droite | Deplace le focus vers la fenetre de droite |
| `SUPER + fleche haut` | Focus en haut | Deplace le focus vers la fenetre du dessus |
| `SUPER + fleche bas` | Focus en bas | Deplace le focus vers la fenetre du dessous |
| `SUPER + CTRL + fleche gauche` | Reduire a gauche | Reduit la largeur de la fenetre active (repete si maintenu) |
| `SUPER + CTRL + fleche droite` | Agrandir a droite | Augmente la largeur de la fenetre active (repete si maintenu) |
| `SUPER + CTRL + fleche haut` | Reduire en haut | Reduit la hauteur de la fenetre active (repete si maintenu) |
| `SUPER + CTRL + fleche bas` | Agrandir en bas | Augmente la hauteur de la fenetre active (repete si maintenu) |
| `SUPER + clic gauche souris` | Deplacer fenetre | Maintenez SUPER et faites glisser avec le clic gauche pour deplacer une fenetre |
| `SUPER + clic droit souris` | Redimensionner fenetre | Maintenez SUPER et faites glisser avec le clic droit pour redimensionner une fenetre |

### 2.10 Multi-ecrans

Cette configuration supporte 3 ecrans avec bande glissante circulaire :
- **HDMI-A-1** : ecran externe gauche, 1920x1200 a 60Hz (workspace 1 par defaut)
- **eDP-1** : ecran du laptop (centre), 2560x1600 a 120Hz, scale 1.25 (workspace 2 par defaut)
- **DP-2** : ecran externe droite, 1920x1200 a 60Hz (workspace 3 par defaut)

| Raccourci | Action | Description |
|-----------|--------|-------------|
| `SUPER + virgule (,)` | Focus ecran gauche | Deplace le focus vers l'ecran de gauche |
| `SUPER + point (.)` | Focus ecran droite | Deplace le focus vers l'ecran de droite |
| `SUPER + slash (/)` | Focus ecran principal | Deplace le focus vers l'ecran principal (laptop, moniteur 0) |
| `SUPER + SHIFT + virgule (,)` | Deplacer workspace a gauche | Envoie le workspace actuel vers l'ecran de gauche |
| `SUPER + SHIFT + point (.)` | Deplacer workspace a droite | Envoie le workspace actuel vers l'ecran de droite |

### 2.11 Scratchpad (terminal rapide)

| Raccourci | Action | Description |
|-----------|--------|-------------|
| `SUPER + ` (backtick/accent grave) | Afficher/cacher le scratchpad | Le scratchpad est un terminal flottant toujours disponible. Il apparait au centre de l'ecran (80% de largeur, 60% de hauteur) avec une transparence accrue. Parfait pour une commande rapide sans quitter ce que vous faites. Appuyez a nouveau pour le cacher. |

---

## 3. Architecture des fichiers

### 3.1 Qu'est-ce que GNU Stow ?

GNU Stow est un outil qui cree des **liens symboliques** (symlinks). Un lien symbolique
est comme un raccourci : au lieu de copier un fichier, on cree un pointeur vers le fichier
original.

**Pourquoi c'est utile ?** Cela permet de garder tous vos fichiers de configuration dans
un seul dossier (le repo Git) tout en les rendant accessibles la ou les programmes les
attendent (dans `~/.config/`).

**Comment ca marche ?** Quand vous executez `stow */` depuis le dossier du repo :
- Le dossier `kitty/.config/kitty/kitty.conf` cree un lien vers `~/.config/kitty/kitty.conf`
- Le dossier `hypr/.config/hypr/hyprland.conf` cree un lien vers `~/.config/hypr/hyprland.conf`
- Et ainsi de suite pour chaque sous-dossier.

Ainsi, quand Hyprland cherche sa config dans `~/.config/hypr/hyprland.conf`, il trouve le
lien qui pointe vers le fichier dans votre repo. Si vous modifiez le fichier dans le repo,
le changement est immediat. Si vous modifiez via le lien, c'est le fichier du repo qui
est modifie. Les deux chemins pointent vers le meme fichier.

### 3.2 Structure du depot

```
dotfiles/
|
|-- install.sh                          # Script d'installation automatique
|-- README.md                           # Presentation du projet
|-- INSTALL.md                          # Guide d'installation
|-- STRUCTURE.txt                       # Schema de la structure des fichiers
|
|-- hypr/                               # Configuration Hyprland
|   |-- .config/hypr/
|       |-- hyprland.conf               # Fichier racine : env, sources conf.d/
|       |-- conf.d/                     # Sous-fichiers modulaires
|       |   |-- monitors.conf           # 3 ecrans + assignation workspaces
|       |   |-- autostart.conf          # Programmes lances au demarrage
|       |   |-- input.conf              # Clavier AZERTY, trackpad, gestes
|       |   |-- appearance.conf         # Bordures, blur, ombres, animations
|       |   |-- layout.conf             # Algorithme tiling (dwindle), gaps
|       |   |-- keybinds.conf           # Tous les raccourcis clavier
|       |   |-- windowrules.conf        # Opacite, workspaces, fenetres flottantes
|       |-- hyprlock.conf               # Ecran de verrouillage
|       |-- hypridle.conf               # Gestion inactivite
|       |-- hyprpaper.conf              # Wallpaper (syntaxe v0.8+)
|       |-- scripts/
|           |-- workspace-strip.sh      # Bande glissante circulaire
|
|-- waybar/                             # Barre de statut (ilots groupes)
|   |-- .config/waybar/
|       |-- config                      # Modules JSON (groupes, ilots)
|       |-- style.css                   # CSS avec couleurs Pywal
|       |-- icons/                      # Icones personnalisees
|       |   |-- claude.png              # Logo Claude Code (18px, waybar)
|       |   |-- claude-64.png           # Logo Claude Code (64px, notifications)
|       |-- scripts/
|           |-- power-menu.sh           # Menu arret/redemarrage/verrouillage
|           |-- dashboard.sh            # Menu rapide des parametres systeme
|           |-- wallpaper-picker.sh     # Selection et application de wallpaper
|           |-- mullvad-status.sh       # Statut du VPN Mullvad (JSON)
|           |-- mullvad-toggle.sh       # Activer/desactiver le VPN
|           |-- gammastep-status.sh     # Statut du filtre lumiere bleue
|           |-- gammastep-toggle.sh     # Activer/desactiver gammastep
|           |-- gammastep-location.sh   # Configurer la localisation gammastep
|           |-- speech-indicator.sh     # Indicateur dictee vocale
|           |-- speech-toggle.sh        # Activer/desactiver la dictee vocale
|           |-- keybinds-visual.sh      # Affichage visuel des raccourcis
|           |-- claude-cheatsheet.sh    # Cheat sheet Claude Code (yad popup)
|           |-- ly-pywal.sh             # Integration pywal + ly
|
|-- kitty/                              # Terminal
|   |-- .config/kitty/
|       |-- kitty.conf                  # Police, transparence, couleurs (via Pywal),
|                                       #   onglets, curseur, scrollback
|
|-- mako/                               # Notifications
|   |-- .config/mako/
|       |-- config                      # Position, police, couleurs (via Pywal),
|                                       #   timeout, icones, arrondi
|
|-- wofi/                               # Lanceur d'applications
|   |-- .config/wofi/
|       |-- config                      # Configuration (allow_images=true)
|       |-- style.css                   # Style visuel du lanceur : fond
|                                       #   semi-transparent, arrondi, couleurs
|
|-- starship/                           # Prompt du terminal
|   |-- .config/
|       |-- starship.toml               # Format du prompt : utilisateur, hote,
|                                       #   dossier, branche Git, icones
|
|-- gtk/                                # Apparence des applications GTK
|   |-- .config/gtk-3.0/
|       |-- settings.ini                # Theme GTK (Arc-Dark), icones (Papirus-Dark),
|                                       #   curseur (Capitaine), police (Noto Sans)
|
|-- bash/                               # Configuration du shell
|   |-- .bashrc                         # Alias, historique, initialisation
|   |                                   #   Starship, chargement couleurs Pywal
|   |-- .bash_profile                   # Chargement de .bashrc, demarrage
|                                       #   automatique de Hyprland au login
|
|-- pywal/                              # Templates de couleurs Pywal
|   |-- .config/wal/templates/
|       |-- colors-hyprland.conf        # Variables de couleur pour Hyprland
|       |                               #   (bordures de fenetres)
|       |-- colors-waybar.css           # Variables CSS pour Waybar
|       |-- colors-kitty.conf           # Couleurs du terminal Kitty
|       |-- colors-mako                 # Couleurs des notifications Mako
|
|-- maintenance/                        # Maintenance systeme et backup
    |-- .local/bin/
    |   |-- borg_backup.sh              # Backup borg chiffre (manuel)
    |   |-- borg_backup_reminder.sh     # Rappel mensuel backup (notif + daily note)
    |   |-- btrfs_snapshot.sh           # Snapshot Btrfs @home (copie vers /usr/local/bin/)
    |   |-- cache_cleanup.sh            # Nettoyage caches (pacman, yay, pip, etc.)
    |   |-- orphan_check.sh             # Detection paquets orphelins
    |   |-- daily_note_create.sh        # Creation daily note Obsidian
    |   |-- daily_task_carryover.sh     # Report taches non terminees
    |   |-- backlog_review_reminder.sh  # Rappel hebdo review backlog
    |   |-- monthly_review.sh           # Resume mensuel Obsidian
    |-- .config/systemd/user/
        |-- borg-backup-reminder.service
        |-- borg-backup-reminder.timer  # 1er du mois, 9h
        |-- cache-cleanup.service
        |-- cache-cleanup.timer         # 15 du mois, 14h
        |-- orphan-check.service
        |-- orphan-check.timer          # 15 du mois, 14h30
        |-- daily-note.service
        |-- daily-note.timer            # Chaque jour, 7h
        |-- daily-task-carryover.service
        |-- daily-task-carryover.timer  # Chaque jour, 7h05
        |-- backlog-review.service
        |-- backlog-review.timer        # Chaque lundi, 9h
        |-- monthly-review.service
        |-- monthly-review.timer        # Dernier jour du mois, 20h
```

### 3.3 Fichiers importants hors du depot

Certains fichiers sont generes automatiquement et ne sont pas dans le repo :

- `~/.cache/wal/` : Dossier genere par Pywal contenant les couleurs calculees
  - `colors-hyprland.conf` : Couleurs pour Hyprland (genere depuis le template)
  - `colors-waybar.css` : Couleurs pour Waybar (lien symbolique vers `~/.config/waybar/`)
  - `colors-kitty.conf` : Couleurs pour Kitty
  - `colors-mako` : Couleurs pour Mako
  - `sequences` : Sequences d'echappement pour appliquer les couleurs au terminal
  - `colors-tty.sh` : Couleurs pour le TTY (terminal hors Wayland)
- `~/50-59_medias/51_fonds_ecran/wallpaper.jpg` : Le wallpaper actif (copie par le script de wallpaper)

---

## 4. Systeme de couleurs (Pywal)

### 4.1 Qu'est-ce que Pywal ?

Pywal (Python Wallpaper) est un outil qui genere une palette de 16 couleurs a partir de
votre fond d'ecran. Ces couleurs sont ensuite appliquees automatiquement a tous les
elements de votre bureau : le terminal, la barre, les bordures de fenetres, les
notifications, etc.

**Resultat** : tout votre bureau est harmonise avec votre fond d'ecran. Changez de
wallpaper, et tout le theme de couleurs s'adapte automatiquement.

### 4.2 Comment ca fonctionne ?

1. **Vous choisissez une image** (wallpaper)
2. **Pywal analyse l'image** et en extrait 16 couleurs dominantes
3. **Pywal ecrit ces couleurs** dans des fichiers de cache (`~/.cache/wal/`)
4. **Les templates sont remplis** : chaque template dans `~/.config/wal/templates/` est
   traite, et les variables `{color0}`, `{color1}`, etc. sont remplacees par les vraies
   couleurs
5. **Les programmes chargent les couleurs** : Hyprland source le fichier genere, Kitty
   l'inclut, Waybar l'importe en CSS, Mako l'inclut.

### 4.3 Les templates

Les templates sont les modeles que Pywal utilise pour generer les fichiers de couleurs
finaux. Ils se trouvent dans `pywal/.config/wal/templates/`.

#### colors-hyprland.conf (pour Hyprland)
```
$background = rgb({background.strip})
$foreground = rgb({foreground.strip})
$color0 = rgb({color0.strip})
$color1 = rgb({color1.strip})
...
```
Ce fichier definit des variables Hyprland (`$color1`, `$color2`, etc.) qui sont ensuite
utilisees dans `hyprland.conf` pour les bordures de fenetres actives/inactives.
La syntaxe `{color1.strip}` genere la couleur sans le `#` (ex: `89b4fa` au lieu de `#89b4fa`).

#### colors-waybar.css (pour Waybar)
```
@define-color background {background};
@define-color foreground {foreground};
@define-color color0 {color0};
@define-color color1 {color1};
...
```
Ce fichier definit des variables CSS GTK que le fichier `style.css` de Waybar utilise via
`@color1`, `@foreground`, etc. Il est importe en haut du CSS avec `@import "colors-waybar.css"`.

#### colors-kitty.conf (pour le terminal Kitty)
```
foreground {foreground}
background {background}
color0 {color0}
color1 {color1}
...
```
Ce fichier est inclus par `kitty.conf` avec la directive `include ~/.cache/wal/colors-kitty.conf`.
Il remplace les couleurs par defaut du terminal par celles extraites du wallpaper.

#### colors-mako (pour les notifications)
```
background-color={background}
text-color={foreground}
border-color={color1}
```
Ce fichier est inclus par la config de Mako avec `include=~/.cache/wal/colors-mako`.
Il applique les couleurs du wallpaper aux notifications.

### 4.4 Comment changer de theme

#### Methode 1 : Depuis une image (wallpaper)
```bash
# Appliquer un theme a partir d'une image
wal -i ~/50-59_medias/51_fonds_ecran/mon-image.jpg

# L'option -n empeche de changer le wallpaper (juste les couleurs)
wal -i ~/50-59_medias/51_fonds_ecran/mon-image.jpg -n
```
Le script `wallpaper-picker.sh` (accessible via Waybar, clic droit sur l'icone theme)
fait tout automatiquement : il copie l'image, lance Pywal, recharge Hyprpaper, et
relance Waybar et Mako.

#### Methode 2 : Depuis un theme predifini
```bash
# Lister tous les themes disponibles
wal --theme

# Appliquer un theme predifini (ex: base16-mocha, le theme initial)
wal --theme base16-mocha

# Themes populaires a essayer :
wal --theme base16-nord
wal --theme base16-gruvbox-dark-hard
wal --theme base16-dracula
wal --theme base16-solarized-dark
```

#### Methode 3 : Via l'interface graphique (Waybar)
Clic droit sur l'icone palette (theme) dans Waybar. Un selecteur de fichier apparait.
Choisissez une image et le theme s'applique automatiquement.

#### Restaurer le theme au demarrage
La commande `wal -R` dans l'autostart de Hyprland restaure automatiquement le dernier
theme Pywal a chaque connexion. Pas besoin de reappliquer manuellement.

### 4.5 Ou les couleurs sont-elles utilisees ?

| Element | Couleurs appliquees |
|---------|-------------------|
| Bordures de fenetres (active) | `$color1` et `$color2` en degrade a 45 degres |
| Bordures de fenetres (inactive) | `$color0` |
| Waybar (barre) | Bordures, texte actif, fond des modules |
| Terminal (kitty) | Fond, texte, et les 16 couleurs du terminal |
| Notifications (mako) | Fond, texte, bordure |
| Wofi (lanceur) | Utilise les couleurs Catppuccin par defaut (pourrait etre connecte a Pywal) |

---

## 5. Modules Waybar

Waybar est la barre de statut en haut de l'ecran. Elle est divisee en trois zones :
gauche, centre, droite. Chaque zone contient des "modules" qui affichent des informations
ou offrent des interactions.

Le design utilise un style "ilots" : les modules sont regroupes en blocs arrondis avec
un fond semi-transparent et des bordures colorees par Pywal.

### 5.1 Zone gauche

#### Menu Arch (`custom/arch-menu`)
- **Icone** : Logo Arch Linux
- **Clic** : Ouvre le menu d'alimentation (power menu) avec les options :
  - Verrouiller l'ecran
  - Mise en veille
  - Eteindre
  - Redemarrer
  - Deconnexion
- **Style** : Ilot individuel avec bordure `color1`

#### Claude Code (`custom/claude-code`)
- **Affichage** : Logo Claude Code (favicon 18px via CSS `background-image`)
- **Clic** : Ouvre la cheat sheet Claude Code (popup yad avec skills, MCPs, agents, hooks)
- **Raccourci** : SUPER+ALT+C
- **Style** : Ilot individuel avec fond semi-transparent

#### Media (`mpris`)
- **Affichage** : Artiste et titre de la musique en cours de lecture
- **Icones** : Icone lecture ou pause selon l'etat
- **Clic gauche** : Lecture/Pause
- **Clic droit** : Piste suivante
- **Molette** : Ajuster le volume du lecteur
- **Style** : Ilot individuel avec bordure `color2`. Texte colore quand la musique joue, grise en pause.
- **Fonctionne avec** : Tout lecteur compatible MPRIS (VLC, Brave, Firefox, Spotify, etc.) via `playerctl`

### 5.2 Zone centre

#### Horloge (`clock`)
- **Affichage** : Heure au format HH:MM
- **Clic** : Bascule vers le format complet : jour, date, heure avec secondes
- **Tooltip** : Calendrier du mois en cours
- **Style** : Connecte au module workspaces (coin arrondi a gauche uniquement)

#### Workspaces (`hyprland/workspaces`)
- **Affichage** : Points (●) pour chaque workspace. 6 persistants (1-6).
- **Clic** : Active le workspace clique
- **Molette** : Navigue entre les workspaces
- **Style** : Le workspace actif est mis en evidence avec un degrade colore (`color1` vers `color2`)
  et un texte plus grand. Les workspaces inactifs sont plus petits et semi-transparents.

### 5.3 Zone droite

#### Memoire RAM (`memory`)
- **Affichage** : Icone RAM + pourcentage d'utilisation
- **Clic** : Bascule vers l'affichage en Go (utilise/total)
- **Tooltip** : Details complets (RAM, pourcentage, Swap)
- **Clic (module)** : Ouvre btop dans un nouveau terminal
- **Style** : Ilot individuel avec bordure `color5`

#### VPN Mullvad (`custom/mullvad`)
- **Affichage** : Icone indiquant si le VPN est connecte ou deconnecte
- **Clic gauche** : Active/desactive le VPN Mullvad
- **Clic droit** : Ouvre l'application Mullvad VPN
- **Tooltip** : Informations sur la connexion VPN
- **Mise a jour** : Toutes les 5 secondes
- **Style** : Connecte aux modules Network et Gammastep (bloc reseau)

#### Reseau (`network`)
- **Affichage** : Icone WiFi (signal variable) + nom du reseau, ou icone Ethernet + interface
- **Deconnecte** : Icone specifique
- **Clic gauche** : Ouvre l'editeur de connexions reseau (graphique)
- **Clic droit** : Ouvre `nmtui` (interface reseau en mode texte dans le terminal)
- **Tooltip** : Adresse IP, force du signal, passerelle, debit montant/descendant
- **Style** : Au milieu du bloc reseau (pas de coins arrondis)

#### Gammastep (`custom/gammastep`)
- **Affichage** : Icone avec couleur variable selon la periode :
  - Jour : bleu
  - Lever de soleil : orange
  - Coucher de soleil : jaune
  - Nuit : rouge/rose
  - Desactive : gris
- **Clic** : Active ou desactive le filtre de lumiere bleue
- **Tooltip** : Etat actuel de Gammastep
- **Style** : A droite du bloc reseau (coin arrondi a droite)

#### Batterie (`battery`)
- **Affichage** : Icone batterie (variable selon le niveau) + pourcentage
- **En charge** : Icone eclair
- **Branchee** : Icone prise
- **Clic** : Bascule vers l'affichage du temps restant
- **Tooltip** : Temps restant, puissance, sante de la batterie, cycles
- **Alertes visuelles** :
  - En dessous de 30% : couleur d'alerte (`color3`), clignotement lent
  - En dessous de 15% : couleur critique (`color1`), clignotement rapide
- **Style** : Ilot individuel

#### Dashboard (`custom/dashboard`)
- **Icone** : Loupe/recherche
- **Clic** : Ouvre un menu rapide avec les options :
  - Themes GTK (nwg-look)
  - Affichages (wdisplays)
  - Audio (pavucontrol)
  - Reseau (nm-connection-editor)
  - Bluetooth (blueman-manager)
  - Configuration Hyprland (ouvre le fichier dans micro)
  - Moniteur systeme (btop)
  - Infos systeme (fastfetch)
- **Style** : Connecte au module Theme (bloc outils)

#### Theme (`custom/theme`)
- **Icone** : Palette de peinture
- **Clic gauche** : Ouvre nwg-look pour configurer les themes GTK
- **Clic droit** : Ouvre le selecteur de wallpaper (wallpaper-picker.sh).
  Choisissez une image et le theme Pywal s'applique automatiquement.
- **Style** : A droite du bloc outils (coin arrondi a droite)

#### Indicateur dictee vocale (`custom/speech-indicator`)
- **Affichage** : Icone microphone
- **Active** : Icone coloree avec animation de pulsation (la dictee est en cours)
- **Inactive** : Icone grisee
- **Clic** : Active/desactive la dictee vocale
- **Mise a jour** : Toutes les secondes
- **Style** : Connecte au tray (bloc systeme)

#### Tray (barre systeme) (`tray`)
- **Affichage** : Icones des applications en arriere-plan (NetworkManager, Blueman,
  Mullvad, etc.)
- **Taille des icones** : 18px
- **Style** : A droite du bloc systeme (coin arrondi a droite)

---

## 6. Gestion de l'inactivite et ecran de verrouillage

### 6.1 Hypridle (inactivite)

Hypridle gere automatiquement l'inactivite avec trois niveaux progressifs :

| Delai | Action | Description |
|-------|--------|-------------|
| 4 minutes (240s) | Baisser la luminosite a 10% | La luminosite est sauvegardee et reduite. Elle revient a la normale quand vous bougez la souris ou touchez le clavier. |
| 5 minutes (300s) | Verrouiller la session | L'ecran de verrouillage hyprlock apparait. Vous devez entrer votre mot de passe. |
| 10 minutes (600s) | Eteindre les ecrans (DPMS off) | Les ecrans s'eteignent completement pour economiser l'energie. Ils se rallument au moindre mouvement. |

De plus :
- Avant la mise en veille (sleep), la session est automatiquement verrouillee.
- Apres la sortie de veille, les ecrans sont rallumes.
- Les inhibiteurs D-Bus sont respectes (ex: une video en plein ecran empeche le verrouillage).

### 6.2 Hyprlock (ecran de verrouillage)

L'ecran de verrouillage affiche :
- **Fond** : Votre wallpaper actuel avec un effet de flou (3 passes, taille 7)
- **Heure** : Grande horloge en police JetBrains Mono Bold, taille 150
- **Date** : Jour et date en dessous de l'heure, taille 28
- **Message** : "Bienvenue, [votre nom d'utilisateur]"
- **Champ de mot de passe** : Zone de saisie centree avec bordure bleue, fond sombre.
  Le texte "Mot de passe..." est affiche comme placeholder. En cas d'erreur, le message
  "Incorrect !" apparait en rouge.

---

## 7. Axes d'amelioration

Voici des idees pour faire evoluer cette configuration. Elles sont classees par ordre de
difficulte et d'utilite.

### 7.1 Gestionnaire de presse-papiers (`cliphist`)

**Difficulte** : Facile | **Utilite** : Elevee

Actuellement, le presse-papiers ne garde que le dernier element copie. Avec `cliphist`,
vous aurez un historique complet de tout ce que vous copiez (texte et images).

```bash
# Installation
sudo pacman -S cliphist wl-clipboard

# Ajouter dans hyprland.conf (autostart)
exec-once = wl-paste --type text --watch cliphist store
exec-once = wl-paste --type image --watch cliphist store

# Ajouter un keybind
bind = $mainMod, P, exec, cliphist list | wofi --dmenu | cliphist decode | wl-copy
```

### 7.2 Centre de notifications (`swaync`)

**Difficulte** : Facile | **Utilite** : Moyenne

Mako affiche les notifications mais ne les garde pas. SwayNC (Sway Notification Center)
ajoute un panneau lateral avec l'historique des notifications et un mode "Ne pas deranger".

```bash
# Installation (remplacerait mako)
yay -S swaync

# Remplacer "mako &" par "swaync &" dans l'autostart de hyprland.conf
# Ajouter un keybind pour ouvrir le panneau
bind = $mainMod, W, exec, swaync-client -t
```

### 7.3 Enregistrement d'ecran

**Difficulte** : Facile | **Utilite** : Moyenne

Actuellement, seules les captures d'ecran sont configurees. Pour enregistrer des videos :

**Option 1 : wf-recorder (leger)**
```bash
sudo pacman -S wf-recorder

# Ajouter des keybinds
# Commencer l'enregistrement
bind = $mainMod SHIFT, Print, exec, wf-recorder -f ~/Videos/recording-$(date +%Y%m%d-%H%M%S).mp4
# Arreter l'enregistrement
bind = $mainMod SHIFT, BackSpace, exec, pkill wf-recorder
```

**Option 2 : OBS Studio (complet)**
```bash
sudo pacman -S obs-studio
# OBS offre bien plus de fonctionnalites (scenes, sources, streaming)
# mais consomme plus de ressources
```

### 7.4 Plugin Hyprgrass (gestes trackpad)

**Difficulte** : Moyenne | **Utilite** : Elevee (si laptop)

Hyprgrass ajoute des gestes multi-doigts avances au trackpad (swipe pour changer de
workspace, pinch pour zoomer, etc.). Le plugin a echoue a la compilation lors de
l'installation initiale, mais cela peut etre lie a une incompatibilite de version
temporaire.

```bash
# Retenter l'installation
hyprpm update
hyprpm add https://github.com/horriblename/hyprgrass
hyprpm enable hyprgrass

# Exemples de gestes a configurer dans hyprland.conf
plugin {
    touch_gestures {
        sensitivity = 4.0
        workspace_swipe_fingers = 3      # 3 doigts pour changer de workspace
        workspace_swipe_edge = false
    }
}
```
Note : Verifiez la compatibilite avec votre version de Hyprland avant de retenter.

### 7.5 Theme automatique au changement de wallpaper

**Difficulte** : Facile | **Utilite** : Moyenne

Le script `wallpaper-picker.sh` fait deja cela pour les changements manuels. On pourrait
aller plus loin avec un changement automatique periodique :

```bash
#!/bin/bash
# Script: auto-wallpaper.sh
# Change le wallpaper aleatoirement depuis un dossier

WALLPAPER_DIR=~/50-59_medias/51_fonds_ecran
WALLPAPER=$(find "$WALLPAPER_DIR" -type f \( -name "*.jpg" -o -name "*.png" \) | shuf -n 1)

if [ -n "$WALLPAPER" ]; then
    cp "$WALLPAPER" ~/50-59_medias/51_fonds_ecran/wallpaper.jpg
    wal -i ~/50-59_medias/51_fonds_ecran/wallpaper.jpg -n
    hyprctl hyprpaper unload all
    hyprctl hyprpaper preload ~/50-59_medias/51_fonds_ecran/wallpaper.jpg
    hyprctl hyprpaper wallpaper ",~/50-59_medias/51_fonds_ecran/wallpaper.jpg"
    pkill waybar; waybar &
    pkill mako; mako &
fi
```

On pourrait l'executer periodiquement avec un timer systemd ou un cron.

### 7.6 Themes alternatifs pour Hyprlock

**Difficulte** : Moyenne | **Utilite** : Faible (esthetique)

L'ecran de verrouillage actuel est fonctionnel mais basique. Hyprlock supporte des
configurations avancees :

- Ajouter un avatar utilisateur (image ronde)
- Integrer les couleurs Pywal dans hyprlock.conf (creer un template Pywal pour hyprlock)
- Ajouter des widgets (meteo, nombre de notifications, musique en cours)
- Ajouter un effet de parallaxe sur le fond

Exemple pour integrer Pywal dans hyprlock :
```
# Creer un template pywal/.config/wal/templates/colors-hyprlock.conf
# et adapter hyprlock.conf pour utiliser les couleurs generees
```

### 7.7 Optimisation de l'autostart

**Difficulte** : Facile | **Utilite** : Moyenne

L'autostart actuel lance tous les programmes simultanement. On pourrait ameliorer le
temps de demarrage en :

1. **Retardant les services non critiques** :
```
# Au lieu de tout lancer en meme temps, echelonner :
exec-once = waybar &
exec-once = hyprpaper &
exec-once = sleep 2 && mako &
exec-once = sleep 3 && mullvad-vpn &
exec-once = sleep 3 && nm-applet &
exec-once = sleep 3 && blueman-applet &
exec-once = sleep 5 && nwg-dock-hyprland -d -x -i 48 -mb 8 &
```

2. **Utilisant des services systemd user** pour les daemons (pipewire, mako, etc.)
   au lieu de les lancer depuis Hyprland.

### 7.8 Regles de workspace pour plus d'applications

**Difficulte** : Facile | **Utilite** : Moyenne

Actuellement, seules quelques applications sont assignees a des workspaces specifiques.
On pourrait en ajouter davantage pour une meilleure organisation :

```
# Exemples a ajouter dans hyprland.conf

# Messagerie sur workspace 6
windowrule {
    name = ws-telegram
    match:class = ^(org.telegram.desktop)$
    workspace = 6
}

windowrule {
    name = ws-vesktop
    match:class = ^(vesktop)$
    workspace = 6
}

# Bureautique sur workspace 5 (avec Nautilus)
windowrule {
    name = ws-libreoffice
    match:class = ^(libreoffice.*)$
    workspace = 5
}

# Bitwarden flottant
windowrule {
    name = float-bitwarden
    match:class = ^(Bitwarden)$
    float = on
    size = 400 600
    center = on
}
```

### 7.9 Autres idees a explorer

- **Swayosd** : Affichage visuel (OSD) pour le volume et la luminosite, plus joli que
  les notifications par defaut.
- **Hyprsunset** : Alternative a Gammastep, native pour Hyprland, pour le filtre de
  lumiere bleue.
- **Hyprspace** : Plugin d'overview alternatif a hyprexpo avec un style different.
- **AGS/Aylur's GTK Shell** : Framework pour creer des widgets de bureau personnalises
  (remplacement plus avance de Waybar).

---

## 8. Maintenance et backup

Le package `maintenance/` fournit une infrastructure complete de maintenance systeme et de
sauvegarde, entierement automatisee via des timers systemd.

### 8.1 Scripts de maintenance

| Script | Declenchement | Description |
|--------|--------------|-------------|
| `borg_backup.sh` | Manuel | Backup chiffre borg vers disque externe avec dedup, compression zstd, retention 6 mois |
| `borg_backup_reminder.sh` | 1er du mois, 9h | Notification critique + tache dans la daily note Obsidian |
| `btrfs_snapshot.sh` | Dimanche, 3h (root) | Snapshot read-only de @home, rotation a 4 snapshots |
| `cache_cleanup.sh` | 15 du mois, 14h | Nettoyage cache pacman, yay, pip, Electron, thumbnails, corbeille |
| `orphan_check.sh` | 15 du mois, 14h30 | Detection paquets orphelins (notification seule, pas de suppression) |
| `daily_note_create.sh` | Chaque jour, 7h | Creation automatique de la daily note Obsidian |
| `daily_task_carryover.sh` | Chaque jour, 7h05 | Report des taches non terminees de la veille |
| `backlog_review_reminder.sh` | Lundi, 9h | Rappel de review du backlog avec count des taches |
| `monthly_review.sh` | Dernier jour du mois, 20h | Resume mensuel avec stats de completion |

### 8.2 Timers systemd

Tous les timers ont `Persistent=true` : si le PC etait eteint au moment prevu, l'action
se declenche au prochain demarrage.

| Timer | Type | Calendrier |
|-------|------|-----------|
| `daily-note.timer` | user | `*-*-* 07:00:00` |
| `daily-task-carryover.timer` | user | `*-*-* 07:05:00` |
| `backlog-review.timer` | user | `Mon *-*-* 09:00:00` |
| `borg-backup-reminder.timer` | user | `*-*-01 09:00:00` |
| `cache-cleanup.timer` | user | `*-*-15 14:00:00` |
| `orphan-check.timer` | user | `*-*-15 14:30:00` |
| `monthly-review.timer` | user | `*-*~1 20:00:00` |
| `btrfs-snapshot.timer` | system | `Sun *-*-* 03:00:00` |

**Commandes utiles pour les timers :**

```bash
# Lister tous les user timers
systemctl --user list-timers --all

# Lister le timer systeme btrfs
sudo systemctl list-timers | grep btrfs

# Declencher manuellement un service
systemctl --user start cache-cleanup.service

# Voir les logs d'un service
journalctl --user -u cache-cleanup.service -n 20
```

### 8.3 Borg Backup

Borg est un outil de backup avec deduplication et chiffrement. Le script `borg_backup.sh`
est lance manuellement apres avoir branche un disque externe.

**Commandes borg utiles :**

```bash
# Lister les archives
borg list /run/media/alferann/BACKUP/borg

# Voir les details d'une archive
borg info /run/media/alferann/BACKUP/borg::archive-name

# Extraire un fichier specifique
borg extract /run/media/alferann/BACKUP/borg::archive-name home/alferann/fichier.txt

# Verifier l'integrite du depot
borg check /run/media/alferann/BACKUP/borg

# Exporter la cle de chiffrement (a faire apres init !)
borg key export /run/media/alferann/BACKUP/borg ~/14_securite/borg_key_export.txt
```

**Passphrase :** Stockee dans `~/10-19_personnel/14_securite/.borg_passphrase` (chmod 600)
et dans KeePass.

### 8.4 Restauration Btrfs

En cas de probleme, les snapshots Btrfs permettent de restaurer `/home` :

```bash
# 1. Booter sur un USB live Arch
# 2. Monter le top-level Btrfs
mount -o subvolid=5 /dev/nvme0n1p3 /mnt

# 3. Lister les snapshots disponibles
btrfs subvolume list /mnt

# 4. Renommer le @home actuel
mv /mnt/@home /mnt/@home_broken

# 5. Creer un snapshot rw depuis le snapshot de sauvegarde
btrfs subvolume snapshot /mnt/@snapshots_home_YYYYMMDD_HHMMSS /mnt/@home

# 6. Demonter et rebooter
umount /mnt
reboot
```

---

## 9. Commandes utiles

Reference rapide des commandes les plus utiles pour gerer votre systeme.

### 9.1 Hyprland

```bash
hyprctl reload              # Recharger la config sans logout
hyprctl monitors            # Lister les ecrans connectes
hyprctl clients             # Lister les fenetres ouvertes
hyprctl version             # Version de Hyprland
hyprctl dispatch dpms on    # Forcer allumage ecrans
hyprpm list                 # Lister plugins installes

# Logs Hyprland (utile pour debug)
cat /tmp/hypr/$(ls -t /tmp/hypr/ | head -1)/hyprland.log
```

### 9.2 Waybar

```bash
# Recharger Waybar
pkill waybar && waybar &

# Lancer en mode debug
waybar -l debug

# Verifier syntaxe JSON
cat ~/.config/waybar/config | jq .
```

### 9.3 Audio (PipeWire)

```bash
systemctl --user status pipewire          # Statut PipeWire
systemctl --user restart pipewire         # Redemarrer audio
pactl list sinks short                    # Lister sorties audio
wpctl set-volume @DEFAULT_AUDIO_SINK@ 50% # Regler volume
pavucontrol                               # Interface graphique
```

### 9.4 Reseau

```bash
nmtui                                 # Interface reseau (TUI)
nmcli                                 # Network CLI
sudo systemctl restart NetworkManager # Redemarrer reseau
ip addr                               # Voir adresses IP
```

### 9.5 GPU et affichage

```bash
lspci -k | grep -A 3 VGA             # Info GPU et driver
glxinfo | grep -i "amd\|radeon"      # Info GPU OpenGL
hyprctl monitors                      # Resolution et refresh rate
wdisplays                             # Config ecrans (GUI)
```

### 9.6 Trackpad

```bash
libinput list-devices | grep -i touchpad  # Verifier detection
sudo libinput debug-events                # Voir events en direct
```

### 9.7 Gestion paquets

```bash
sudo pacman -Syu             # Mettre a jour tout le systeme
sudo pacman -S paquet        # Installer un paquet officiel
sudo pacman -Rns paquet      # Supprimer paquet + dependances
sudo pacman -Ss recherche    # Chercher un paquet
yay -S paquet                # Installer depuis AUR
yay -Syu                     # Mettre a jour (officiel + AUR)
```

### 9.8 Systeme

```bash
uname -r                    # Version kernel
fastfetch                   # Info systeme (joli)
btop                        # Moniteur systeme
systemd-analyze             # Temps de boot
journalctl -xe              # Logs systeme recents
systemctl list-unit-files --state=enabled  # Services actifs
```

### 9.9 Dotfiles (Git + Stow)

```bash
# Deployer tous les dotfiles
cd ~/dotfiles && stow */

# Voir changements non commites
git diff

# Annuler changements sur un fichier
git checkout -- fichier

# Sauvegarder changements
git add . && git commit -m "Update configs" && git push
```

### 9.10 Pywal (theme dynamique)

```bash
wal -i ~/50-59_medias/51_fonds_ecran/image.jpg -n    # Generer theme depuis image
wal -R                             # Restaurer dernier theme
wal --theme                        # Lister themes predifinis
wal --theme base16-mocha           # Appliquer theme predifini

# Themes populaires a essayer :
wal --theme base16-nord
wal --theme base16-gruvbox-dark-hard
wal --theme base16-dracula
wal --theme base16-solarized-dark

# Apres changement de theme, recharger :
hyprctl reload
pkill waybar && waybar &
pkill mako && mako &
```

---

> **Astuce pour debutant** : Ne changez pas tout en meme temps ! Modifiez un fichier a la
> fois, testez, et si quelque chose casse, vous pouvez toujours revenir en arriere avec Git :
> `git diff` pour voir les changements, `git checkout -- fichier` pour annuler.
