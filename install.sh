#!/usr/bin/env bash
# Ghost in the Shell // Install Script
# Deploie le theme cyber complet sur Ubuntu 24.04
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIGS_DIR="$SCRIPT_DIR/configs"
WALLPAPERS_DIR="$SCRIPT_DIR/wallpapers"
LOG="/tmp/ghost-install-$(date +%Y%m%d-%H%M%S).log"

# --- Couleurs cyber ---
GREEN='\033[38;2;0;255;65m'
CYAN='\033[38;2;0;229;255m'
VIOLET='\033[38;2;185;103;255m'
RED='\033[38;2;255;0;60m'
DIM='\033[2m'
BOLD='\033[1m'
RESET='\033[0m'

info()    { echo -e "${CYAN}[*]${RESET} $1" | tee -a "$LOG"; }
ok()      { echo -e "${GREEN}[+]${RESET} $1" | tee -a "$LOG"; }
warn()    { echo -e "${RED}[!]${RESET} $1" | tee -a "$LOG"; }
step()    { echo -e "\n${VIOLET}${BOLD}=== $1 ===${RESET}" | tee -a "$LOG"; }
skip()    { echo -e "${DIM}    deja installe, skip${RESET}" | tee -a "$LOG"; }

has_cmd() { command -v "$1" &>/dev/null; }

# --- Usage ---
usage() {
    echo -e "${VIOLET}${BOLD}Ghost in the Shell // Installer${RESET}"
    echo ""
    echo -e "Usage: ${GREEN}./install.sh${RESET} [etapes...]"
    echo ""
    echo -e "Sans argument : toutes les etapes sauf ${RED}grub${RESET}"
    echo ""
    echo "Etapes disponibles :"
    echo -e "  ${CYAN}ppa${RESET}         Ajoute les PPAs (hyprland, fastfetch)"
    echo -e "  ${CYAN}packages${RESET}    Installe les paquets apt + Ghostty"
    echo -e "  ${CYAN}rust${RESET}        Installe Rust via rustup"
    echo -e "  ${CYAN}cargo${RESET}       Compile eww, eza, git-delta, du-dust"
    echo -e "  ${CYAN}binaries${RESET}    Telecharge starship, lazygit, lazydocker, glow, yq"
    echo -e "  ${CYAN}fonts${RESET}       JetBrainsMono Nerd Font"
    echo -e "  ${CYAN}shell${RESET}       Zsh, Oh My Zsh, plugins"
    echo -e "  ${CYAN}configs${RESET}     Deploie les fichiers de config"
    echo -e "  ${CYAN}wallpapers${RESET}  Copie les wallpapers dans ~/Images/"
    echo -e "  ${CYAN}vscode${RESET}      Settings + extension SynthWave '84"
    echo -e "  ${CYAN}grub${RESET}        Theme GRUB (sudo, confirmation requise)"
    echo ""
    echo -e "Exemples :"
    echo -e "  ${DIM}./install.sh${RESET}                  # tout sauf grub"
    echo -e "  ${DIM}./install.sh packages configs${RESET} # etapes specifiques"
    echo -e "  ${DIM}./install.sh grub${RESET}             # grub seul"
    echo ""
    echo -e "Log : ${DIM}$LOG${RESET}"
}

# --- Verification ---
if [[ ! -d "$CONFIGS_DIR" ]]; then
    warn "Dossier configs/ introuvable. Lancer ./export.sh d'abord."
    exit 1
fi

# ============================================================
# ETAPES
# ============================================================

do_ppa() {
    step "PPAs"

    if ! grep -rq "cppiber/hyprland" /etc/apt/sources.list.d/ 2>/dev/null; then
        info "Ajout PPA cppiber/hyprland..."
        sudo add-apt-repository -y ppa:cppiber/hyprland 2>&1 | tee -a "$LOG"
        ok "PPA hyprland ajoute"
    else
        skip
    fi

    if ! grep -rq "zhangsongcui3371/fastfetch" /etc/apt/sources.list.d/ 2>/dev/null; then
        info "Ajout PPA fastfetch..."
        sudo add-apt-repository -y ppa:zhangsongcui3371/fastfetch 2>&1 | tee -a "$LOG"
        ok "PPA fastfetch ajoute"
    else
        skip
    fi

    sudo apt-get update -qq 2>&1 | tee -a "$LOG"
    ok "Listes de paquets mises a jour"
}

do_packages() {
    step "Paquets apt"

    local pkgs=(
        # Hyprland & desktop
        hyprland hyprlock hypridle xdg-desktop-portal-hyprland
        waybar wofi mako-notifier
        # Utilitaires
        brightnessctl playerctl wl-clipboard grim slurp swappy
        # Terminal & shell
        zsh fzf ripgrep fd-find
        # Monitoring
        btop cava
        # Bat (batcat sur Ubuntu)
        bat
        # Fastfetch
        fastfetch
        # Build deps pour eww
        libdbusmenu-glib-dev libdbusmenu-gtk3-dev
        libgtk-3-dev libcairo2-dev libpango1.0-dev
        libgtk-layer-shell-dev
        # Divers
        curl wget unzip jq pipewire pipewire-pulse wireplumber
    )

    info "Installation de ${#pkgs[@]} paquets..."
    sudo apt-get install -y "${pkgs[@]}" 2>&1 | tee -a "$LOG"
    ok "Paquets installes"

    # Ghostty
    if ! has_cmd ghostty; then
        info "Ghostty non installe."
        info "Telecharger le .deb depuis https://ghostty.org/download et lancer :"
        info "  sudo dpkg -i ghostty_*.deb && sudo apt-get install -f -y"
        warn "Installation automatique non supportee (pas de PPA officiel)"
    else
        ok "Ghostty deja installe ($(ghostty --version | head -1))"
    fi
}

do_rust() {
    step "Rust"

    if has_cmd rustup; then
        ok "Rust deja installe ($(rustc --version))"
        info "Mise a jour..."
        rustup update 2>&1 | tee -a "$LOG"
    else
        info "Installation de Rust via rustup..."
        curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y 2>&1 | tee -a "$LOG"
        # shellcheck disable=SC1091
        source "$HOME/.cargo/env"
        ok "Rust installe ($(rustc --version))"
    fi
}

do_cargo() {
    step "Cargo (eww, eza, delta, dust)"

    # Ensure cargo is in PATH
    [[ -f "$HOME/.cargo/env" ]] && source "$HOME/.cargo/env"

    if ! has_cmd cargo; then
        warn "cargo introuvable — lancer l'etape 'rust' d'abord"
        return 1
    fi

    # eww
    if ! has_cmd eww; then
        info "Compilation de eww (wayland)... cela peut prendre plusieurs minutes"
        cargo install --git https://github.com/elkowar/eww \
            --no-default-features --features=wayland 2>&1 | tee -a "$LOG"
        ok "eww installe"
    else
        ok "eww deja installe ($(eww --version 2>/dev/null || echo 'ok'))"
    fi

    # eza
    if ! has_cmd eza; then
        info "Installation de eza..."
        cargo install eza 2>&1 | tee -a "$LOG"
        ok "eza installe"
    else
        ok "eza deja installe"
    fi

    # git-delta
    if ! has_cmd delta; then
        info "Installation de git-delta..."
        cargo install git-delta 2>&1 | tee -a "$LOG"
        ok "delta installe"
    else
        ok "delta deja installe"
    fi

    # du-dust
    if ! has_cmd dust; then
        info "Installation de du-dust..."
        cargo install du-dust 2>&1 | tee -a "$LOG"
        ok "dust installe"
    else
        ok "dust deja installe"
    fi
}

do_binaries() {
    step "Binaires (starship, lazygit, lazydocker, glow, yq)"

    local BIN_DIR="$HOME/.local/bin"
    mkdir -p "$BIN_DIR"

    # starship
    if ! has_cmd starship; then
        info "Installation de starship..."
        curl -sS https://starship.rs/install.sh | sh -s -- -y -b "$BIN_DIR" 2>&1 | tee -a "$LOG"
        ok "starship installe"
    else
        ok "starship deja installe ($(starship --version | head -1))"
    fi

    # lazygit
    if ! has_cmd lazygit; then
        info "Installation de lazygit..."
        local lg_version
        lg_version=$(curl -s "https://api.github.com/repos/jesseduffield/lazygit/releases/latest" | jq -r .tag_name | sed 's/^v//')
        curl -Lo /tmp/lazygit.tar.gz \
            "https://github.com/jesseduffield/lazygit/releases/download/v${lg_version}/lazygit_${lg_version}_Linux_x86_64.tar.gz" 2>&1 | tee -a "$LOG"
        tar xzf /tmp/lazygit.tar.gz -C /tmp lazygit
        mv /tmp/lazygit "$BIN_DIR/"
        rm -f /tmp/lazygit.tar.gz
        ok "lazygit $lg_version installe"
    else
        ok "lazygit deja installe"
    fi

    # lazydocker
    if ! has_cmd lazydocker; then
        info "Installation de lazydocker..."
        local ld_version
        ld_version=$(curl -s "https://api.github.com/repos/jesseduffield/lazydocker/releases/latest" | jq -r .tag_name | sed 's/^v//')
        curl -Lo /tmp/lazydocker.tar.gz \
            "https://github.com/jesseduffield/lazydocker/releases/download/v${ld_version}/lazydocker_${ld_version}_Linux_x86_64.tar.gz" 2>&1 | tee -a "$LOG"
        tar xzf /tmp/lazydocker.tar.gz -C /tmp lazydocker
        mv /tmp/lazydocker "$BIN_DIR/"
        rm -f /tmp/lazydocker.tar.gz
        ok "lazydocker $ld_version installe"
    else
        ok "lazydocker deja installe"
    fi

    # glow
    if ! has_cmd glow; then
        info "Installation de glow..."
        local glow_version
        glow_version=$(curl -s "https://api.github.com/repos/charmbracelet/glow/releases/latest" | jq -r .tag_name | sed 's/^v//')
        curl -Lo /tmp/glow.tar.gz \
            "https://github.com/charmbracelet/glow/releases/download/v${glow_version}/glow_${glow_version}_Linux_x86_64.tar.gz" 2>&1 | tee -a "$LOG"
        tar xzf /tmp/glow.tar.gz -C /tmp glow
        mv /tmp/glow "$BIN_DIR/"
        rm -f /tmp/glow.tar.gz
        ok "glow $glow_version installe"
    else
        ok "glow deja installe"
    fi

    # yq
    if ! has_cmd yq; then
        info "Installation de yq..."
        local yq_version
        yq_version=$(curl -s "https://api.github.com/repos/mikefarah/yq/releases/latest" | jq -r .tag_name | sed 's/^v//')
        curl -Lo "$BIN_DIR/yq" \
            "https://github.com/mikefarah/yq/releases/download/v${yq_version}/yq_linux_amd64" 2>&1 | tee -a "$LOG"
        chmod +x "$BIN_DIR/yq"
        ok "yq $yq_version installe"
    else
        ok "yq deja installe"
    fi
}

do_fonts() {
    step "Fonts (JetBrainsMono Nerd Font)"

    local FONT_DIR="$HOME/.local/share/fonts/JetBrainsMono"

    if [[ -d "$FONT_DIR" ]] && ls "$FONT_DIR"/*.ttf &>/dev/null; then
        ok "JetBrainsMono Nerd Font deja installee"
        return
    fi

    info "Telechargement de JetBrainsMono Nerd Font..."
    mkdir -p "$FONT_DIR"
    curl -Lo /tmp/JetBrainsMono.zip \
        "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip" 2>&1 | tee -a "$LOG"
    unzip -o /tmp/JetBrainsMono.zip -d "$FONT_DIR" 2>&1 | tee -a "$LOG"
    rm -f /tmp/JetBrainsMono.zip
    fc-cache -fv 2>&1 | tee -a "$LOG"
    ok "Font installee et cache mis a jour"
}

do_shell() {
    step "Shell (Zsh + Oh My Zsh + plugins)"

    # zsh should already be installed via packages step
    if ! has_cmd zsh; then
        info "Installation de zsh..."
        sudo apt-get install -y zsh 2>&1 | tee -a "$LOG"
    fi

    # Oh My Zsh
    if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
        info "Installation de Oh My Zsh..."
        RUNZSH=no KEEP_ZSHRC=yes \
            sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" 2>&1 | tee -a "$LOG"
        ok "Oh My Zsh installe"
    else
        ok "Oh My Zsh deja installe"
    fi

    # zsh-autosuggestions
    local ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
    if [[ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]]; then
        info "Installation de zsh-autosuggestions..."
        git clone https://github.com/zsh-users/zsh-autosuggestions \
            "$ZSH_CUSTOM/plugins/zsh-autosuggestions" 2>&1 | tee -a "$LOG"
        ok "zsh-autosuggestions installe"
    else
        ok "zsh-autosuggestions deja installe"
    fi

    # zsh-syntax-highlighting
    if [[ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]]; then
        info "Installation de zsh-syntax-highlighting..."
        git clone https://github.com/zsh-users/zsh-syntax-highlighting \
            "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" 2>&1 | tee -a "$LOG"
        ok "zsh-syntax-highlighting installe"
    else
        ok "zsh-syntax-highlighting deja installe"
    fi

    # Change default shell to zsh
    if [[ "$SHELL" != *zsh ]]; then
        info "Changement du shell par defaut vers zsh..."
        chsh -s "$(which zsh)" 2>&1 | tee -a "$LOG"
        ok "Shell par defaut : zsh (actif au prochain login)"
    else
        ok "zsh est deja le shell par defaut"
    fi
}

do_configs() {
    step "Deploiement des configs"

    # Backup
    local BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"
    info "Backup des configs existantes -> $BACKUP_DIR"
    mkdir -p "$BACKUP_DIR"

    deploy() {
        local src="$1" dst="$2"
        if [[ -e "$dst" ]]; then
            local rel
            rel="${dst#"$HOME/"}"
            local backup_path="$BACKUP_DIR/$rel"
            mkdir -p "$(dirname "$backup_path")"
            cp -r "$dst" "$backup_path"
        fi
        mkdir -p "$(dirname "$dst")"
        cp -r "$src" "$dst"
        ok "  $(basename "$dst")"
    }

    # Hyprland
    info "Hyprland..."
    deploy "$CONFIGS_DIR/hypr" "$HOME/.config/hypr"

    # Waybar
    info "Waybar..."
    deploy "$CONFIGS_DIR/waybar" "$HOME/.config/waybar"

    # Wofi
    info "Wofi..."
    deploy "$CONFIGS_DIR/wofi" "$HOME/.config/wofi"

    # Ghostty
    info "Ghostty..."
    deploy "$CONFIGS_DIR/ghostty" "$HOME/.config/ghostty"

    # Mako
    info "Mako..."
    deploy "$CONFIGS_DIR/mako" "$HOME/.config/mako"

    # Starship
    info "Starship..."
    deploy "$CONFIGS_DIR/starship/starship.toml" "$HOME/.config/starship.toml"

    # Btop
    info "Btop..."
    deploy "$CONFIGS_DIR/btop" "$HOME/.config/btop"

    # Cava
    info "Cava..."
    deploy "$CONFIGS_DIR/cava" "$HOME/.config/cava"

    # Bat
    info "Bat..."
    deploy "$CONFIGS_DIR/bat" "$HOME/.config/bat"

    # ncspot
    info "ncspot..."
    deploy "$CONFIGS_DIR/ncspot" "$HOME/.config/ncspot"
    warn "ncspot necessite Spotify Premium et une compilation manuelle (Rust 1.93 bug)"

    # EWW
    info "EWW..."
    deploy "$CONFIGS_DIR/eww" "$HOME/.config/eww"

    # Fastfetch
    info "Fastfetch..."
    deploy "$CONFIGS_DIR/fastfetch" "$HOME/.config/fastfetch"

    # Shell dotfiles
    info "Shell dotfiles..."
    deploy "$CONFIGS_DIR/shell/.zshrc" "$HOME/.zshrc"
    deploy "$CONFIGS_DIR/shell/.gitconfig" "$HOME/.gitconfig"
    warn ".gitconfig deploye — penser a mettre a jour [user] name/email :"
    warn "  git config --global user.name \"Ton Nom\""
    warn "  git config --global user.email \"ton@email\""

    ok "Configs deployees (backup dans $BACKUP_DIR)"
}

do_wallpapers() {
    step "Wallpapers"

    local IMG_DIR="$HOME/Images"
    mkdir -p "$IMG_DIR"

    if [[ ! -d "$WALLPAPERS_DIR" ]] || [[ -z "$(ls -A "$WALLPAPERS_DIR" 2>/dev/null)" ]]; then
        warn "Dossier wallpapers/ vide ou introuvable"
        return
    fi

    local count=0
    for f in "$WALLPAPERS_DIR"/*; do
        [[ -f "$f" ]] || continue
        cp "$f" "$IMG_DIR/"
        ((count++))
    done
    ok "$count wallpapers copies dans $IMG_DIR"
}

do_vscode() {
    step "VS Code"

    if ! has_cmd code; then
        info "VS Code non installe, skip"
        return
    fi

    # Settings
    local vscode_dir="$HOME/.config/Code/User"
    mkdir -p "$vscode_dir"
    if [[ -f "$CONFIGS_DIR/vscode/settings.json" ]]; then
        if [[ -f "$vscode_dir/settings.json" ]]; then
            cp "$vscode_dir/settings.json" "$vscode_dir/settings.json.bak"
            info "Backup de settings.json existant -> settings.json.bak"
        fi
        cp "$CONFIGS_DIR/vscode/settings.json" "$vscode_dir/settings.json"
        ok "settings.json deploye"
    fi

    # Extension SynthWave '84
    if ! code --list-extensions 2>/dev/null | grep -qi "synthwave"; then
        info "Installation de SynthWave '84..."
        code --install-extension RobbOwen.synthwave-vscode 2>&1 | tee -a "$LOG"
        ok "SynthWave '84 installee"
    else
        ok "SynthWave '84 deja installee"
    fi
}

do_grub() {
    step "GRUB Theme"

    if [[ ! -d "$CONFIGS_DIR/grub" ]]; then
        warn "Pas de theme GRUB dans configs/grub/"
        return
    fi

    echo -e "${RED}${BOLD}"
    echo "  ATTENTION : cette etape modifie la configuration GRUB."
    echo "  Une erreur peut empecher le demarrage du systeme."
    echo -e "${RESET}"
    read -rp "Continuer avec l'installation du theme GRUB ? [y/N] " confirm
    if [[ "$confirm" != [yY] ]]; then
        info "Installation GRUB annulee"
        return
    fi

    local grub_theme_dir="/boot/grub/themes/ghost-cyber"
    sudo mkdir -p "$grub_theme_dir"
    sudo cp "$CONFIGS_DIR/grub/"* "$grub_theme_dir/" 2>&1 | tee -a "$LOG"

    # Ajouter/mettre a jour GRUB_THEME dans /etc/default/grub
    if grep -q "^GRUB_THEME=" /etc/default/grub 2>/dev/null; then
        sudo sed -i "s|^GRUB_THEME=.*|GRUB_THEME=\"$grub_theme_dir/theme.txt\"|" /etc/default/grub
    else
        echo "GRUB_THEME=\"$grub_theme_dir/theme.txt\"" | sudo tee -a /etc/default/grub >/dev/null
    fi

    info "Mise a jour de GRUB..."
    sudo update-grub 2>&1 | tee -a "$LOG"
    ok "Theme GRUB installe"
}

# ============================================================
# MAIN
# ============================================================

echo -e "${GREEN}${BOLD}"
echo '   ╔══════════════════════════════════════════╗'
echo '   ║   Ghost in the Shell // Cyber Installer  ║'
echo '   ╚══════════════════════════════════════════╝'
echo -e "${RESET}"
echo -e "  ${DIM}Log: $LOG${RESET}"
echo ""

ALL_STEPS=(ppa packages rust cargo binaries fonts shell configs wallpapers vscode)
REQUESTED=("${@}")

# Si aucun argument, toutes les etapes sauf grub
if [[ ${#REQUESTED[@]} -eq 0 ]]; then
    REQUESTED=("${ALL_STEPS[@]}")
    info "Execution de toutes les etapes (sauf grub)"
fi

for s in "${REQUESTED[@]}"; do
    case "$s" in
        ppa)        do_ppa ;;
        packages)   do_packages ;;
        rust)       do_rust ;;
        cargo)      do_cargo ;;
        binaries)   do_binaries ;;
        fonts)      do_fonts ;;
        shell)      do_shell ;;
        configs)    do_configs ;;
        wallpapers) do_wallpapers ;;
        vscode)     do_vscode ;;
        grub)       do_grub ;;
        --help|-h)  usage; exit 0 ;;
        *)
            warn "Etape inconnue : $s"
            usage
            exit 1
            ;;
    esac
done

echo ""
echo -e "${GREEN}${BOLD}=== Installation terminee ===${RESET}"
echo -e "${DIM}Log complet : $LOG${RESET}"
echo ""
echo -e "${CYAN}Actions recommandees :${RESET}"
echo -e "  1. Se deconnecter/reconnecter pour activer zsh"
echo -e "  2. Verifier ${VIOLET}~/.gitconfig${RESET} [user] name/email"
echo -e "  3. Lancer ${GREEN}Hyprland${RESET} et profiter du theme cyber"
echo ""
