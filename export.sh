#!/usr/bin/env bash
# Ghost in the Shell // Export Script
# Collecte les configs live depuis ~/.config/ vers configs/
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIGS_DIR="$SCRIPT_DIR/configs"
WALLPAPERS_DIR="$SCRIPT_DIR/wallpapers"

# --- Couleurs cyber ---
GREEN='\033[38;2;0;255;65m'    # #00ff41
CYAN='\033[38;2;0;229;255m'    # #00e5ff
VIOLET='\033[38;2;185;103;255m' # #b967ff
RED='\033[38;2;255;0;60m'      # #ff003c
DIM='\033[2m'
RESET='\033[0m'

info()  { echo -e "${CYAN}[*]${RESET} $1"; }
ok()    { echo -e "${GREEN}[+]${RESET} $1"; }
warn()  { echo -e "${RED}[!]${RESET} $1"; }
header(){ echo -e "\n${VIOLET}=== $1 ===${RESET}"; }

# --- Nettoyage ---
header "Ghost in the Shell // Export"
info "Nettoyage des anciens exports..."
rm -rf "$CONFIGS_DIR" "$WALLPAPERS_DIR"

# --- Helper : copie securisee ---
export_dir() {
    local src="$1" dst="$2"
    shift 2
    if [[ ! -d "$src" ]]; then
        warn "$src introuvable, skip"
        return
    fi
    mkdir -p "$dst"
    if [[ $# -eq 0 ]]; then
        cp -r "$src"/. "$dst"/
    else
        for f in "$@"; do
            if [[ -e "$src/$f" ]]; then
                # Preserve subdirectory structure
                local parent
                parent="$(dirname "$f")"
                [[ "$parent" != "." ]] && mkdir -p "$dst/$parent"
                cp -r "$src/$f" "$dst/$f"
            else
                warn "  $src/$f introuvable"
            fi
        done
    fi
    ok "  -> $dst"
}

export_file() {
    local src="$1" dst="$2"
    if [[ ! -f "$src" ]]; then
        warn "$src introuvable, skip"
        return
    fi
    mkdir -p "$(dirname "$dst")"
    cp "$src" "$dst"
    ok "  -> $dst"
}

# --- Hyprland ---
header "Hyprland"
export_dir "$HOME/.config/hypr" "$CONFIGS_DIR/hypr" \
    hyprland.conf hyprlock.conf hypridle.conf
# Scripts hypr
if [[ -d "$HOME/.config/hypr/scripts" ]]; then
    mkdir -p "$CONFIGS_DIR/hypr/scripts"
    cp "$HOME/.config/hypr/scripts/"* "$CONFIGS_DIR/hypr/scripts/" 2>/dev/null || true
    ok "  -> scripts/"
fi

# --- Waybar ---
header "Waybar"
export_dir "$HOME/.config/waybar" "$CONFIGS_DIR/waybar" config style.css

# --- Wofi ---
header "Wofi"
export_dir "$HOME/.config/wofi" "$CONFIGS_DIR/wofi" config style.css

# --- Ghostty ---
header "Ghostty"
export_dir "$HOME/.config/ghostty" "$CONFIGS_DIR/ghostty" config

# --- Mako ---
header "Mako"
export_dir "$HOME/.config/mako" "$CONFIGS_DIR/mako" config

# --- Starship ---
header "Starship"
export_file "$HOME/.config/starship.toml" "$CONFIGS_DIR/starship/starship.toml"

# --- Btop ---
header "Btop"
export_dir "$HOME/.config/btop" "$CONFIGS_DIR/btop" btop.conf
if [[ -f "$HOME/.config/btop/themes/ghost-cyber.theme" ]]; then
    mkdir -p "$CONFIGS_DIR/btop/themes"
    cp "$HOME/.config/btop/themes/ghost-cyber.theme" "$CONFIGS_DIR/btop/themes/"
    ok "  -> themes/ghost-cyber.theme"
fi

# --- Cava ---
header "Cava"
export_dir "$HOME/.config/cava" "$CONFIGS_DIR/cava" config

# --- Bat ---
header "Bat"
export_dir "$HOME/.config/bat" "$CONFIGS_DIR/bat" config

# --- ncspot ---
header "ncspot"
export_dir "$HOME/.config/ncspot" "$CONFIGS_DIR/ncspot" config.toml

# --- EWW ---
header "EWW"
export_dir "$HOME/.config/eww" "$CONFIGS_DIR/eww" eww.yuck eww.scss

# --- Fastfetch ---
header "Fastfetch"
export_dir "$HOME/.config/fastfetch" "$CONFIGS_DIR/fastfetch" config.jsonc

# --- VS Code ---
header "VS Code"
export_file "$HOME/.config/Code/User/settings.json" "$CONFIGS_DIR/vscode/settings.json"

# --- Shell dotfiles ---
header "Shell"
export_file "$HOME/.zshrc" "$CONFIGS_DIR/shell/.zshrc"
export_file "$HOME/.gitconfig" "$CONFIGS_DIR/shell/.gitconfig"
warn ".gitconfig contient [user] avec nom/email perso — penser a mettre a jour sur la machine cible"

# --- GRUB ---
header "GRUB"
if [[ -d /boot/grub/themes/ghost-cyber ]]; then
    mkdir -p "$CONFIGS_DIR/grub"
    sudo cp /boot/grub/themes/ghost-cyber/theme.txt "$CONFIGS_DIR/grub/" 2>/dev/null || {
        warn "Impossible de copier le theme GRUB (sudo requis)"
    }
    for f in /boot/grub/themes/ghost-cyber/select_*.png; do
        [[ -f "$f" ]] && sudo cp "$f" "$CONFIGS_DIR/grub/"
    done
    # Fix ownership (files copied with sudo are root-owned)
    sudo chown -R "$(id -u):$(id -g)" "$CONFIGS_DIR/grub" 2>/dev/null || true
    ok "  -> configs/grub/"
else
    warn "/boot/grub/themes/ghost-cyber/ introuvable"
fi

# --- Wallpapers ---
header "Wallpapers"
mkdir -p "$WALLPAPERS_DIR"
for f in "$HOME/Images/"*.jpg "$HOME/Images/"*.png; do
    [[ -f "$f" ]] && cp "$f" "$WALLPAPERS_DIR/" && ok "  -> $(basename "$f")"
done

# --- Resume ---
echo ""
header "Export termine"
info "Fichiers collectes :"
echo -e "${DIM}"
find "$CONFIGS_DIR" -type f | sort | while read -r f; do
    echo "  ${f#"$SCRIPT_DIR/"}"
done
echo ""
find "$WALLPAPERS_DIR" -type f | sort | while read -r f; do
    echo "  ${f#"$SCRIPT_DIR/"}"
done
echo -e "${RESET}"
ok "Pret pour git add + git commit"
