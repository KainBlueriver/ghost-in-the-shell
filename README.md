# Ghost in the Shell // Cyber Theme

Theme cyber/neon complet pour Hyprland sur Ubuntu 24.04, inspire de l'esthetique cyberpunk.

## Palette

| Couleur | Hex | Usage |
|---------|-----|-------|
| Fond | `#0a0e14` | Background principal |
| Texte | `#a8c0c8` | Texte par defaut |
| Vert neon | `#00ff41` | Accents, succes, actif |
| Cyan | `#00e5ff` | Info, liens, secondaire |
| Violet | `#b967ff` | Titres, decorations |
| Rouge | `#ff003c` | Erreurs, alertes |

## Applications configurees

Hyprland, Hyprlock, Hypridle, Waybar, Wofi, Ghostty, Mako, Starship, Btop, Cava, Bat, Fastfetch, EWW HUD, ncspot, VS Code (SynthWave '84), FZF, zsh-syntax-highlighting, Git/Delta, GRUB.

## Quick Start

### Exporter les configs (machine source)

```bash
./export.sh
```

Collecte toutes les configs depuis `~/.config/` dans `configs/` et les wallpapers dans `wallpapers/`.

### Installer (machine cible)

```bash
# Tout installer (sauf GRUB)
./install.sh

# Etapes specifiques
./install.sh packages configs

# GRUB seul (demande confirmation)
./install.sh grub
```

### Etapes d'installation

| Etape | Description |
|-------|-------------|
| `ppa` | PPAs cppiber/hyprland + fastfetch |
| `packages` | ~30 paquets apt + message pour Ghostty (.deb manuel) |
| `rust` | Rust via rustup |
| `cargo` | eww (wayland), eza, git-delta, du-dust |
| `binaries` | starship, lazygit, lazydocker, glow, yq depuis GitHub |
| `fonts` | JetBrainsMono Nerd Font |
| `shell` | Zsh, Oh My Zsh, plugins (autosuggestions, syntax-highlighting) |
| `configs` | Deploie tout dans `~/.config/` avec backup |
| `wallpapers` | Copie dans `~/Images/` |
| `vscode` | settings.json + SynthWave '84 |
| `grub` | Theme GRUB (sudo, confirmation requise) |

## PPAs utilises

- **cppiber/hyprland** : Hyprland et composants (hyprlock, hypridle, xdg-desktop-portal-hyprland) pour Ubuntu 24.04
- **zhangsongcui3371/fastfetch** : Version recente de fastfetch

## Notes techniques

- **Waybar CSS** : ne pas utiliser `@define-color` dans `@keyframes` — utiliser les valeurs hex directement
- **Fastfetch** : ne pas utiliser `{#hex}` dans les formats custom — utiliser les escapes ANSI `\033[38;2;R;G;Bm`
- **eww** : compiler depuis git avec `--no-default-features --features=wayland` (pas sur crates.io). Necessite libdbusmenu-glib-dev, libdbusmenu-gtk3-dev, libgtk-3-dev, libcairo2-dev, libpango1.0-dev, libgtk-layer-shell-dev
- **ncspot** : `cargo install` peut echouer avec certaines versions de Rust — compiler depuis le repo git. Necessite Spotify Premium
- **Ghostty** : pas de PPA officiel, installer via .deb depuis ghostty.org
- **Clavier** : configure pour AZERTY (fr latin9)
- **Audio** : PipeWire avec bridge pipewire-pulse (utiliser `wpctl` au lieu de `pactl`)
- **Bat** : le binaire s'appelle `batcat` sur Ubuntu, le `.zshrc` inclut l'alias `cat='batcat'`

## Curseur et icones

- Curseur : Bibata-Modern-Ice
- Icones notifications : Papirus-Dark

## Structure

```
ghost-in-the-shell/
├── export.sh          # Collecte les configs
├── install.sh         # Deploie sur machine cible
├── configs/           # Fichiers de configuration
│   ├── hypr/          # Hyprland, hyprlock, hypridle, scripts
│   ├── waybar/        # config + style.css
│   ├── wofi/          # config + style.css
│   ├── ghostty/       # config
│   ├── mako/          # config
│   ├── starship/      # starship.toml
│   ├── btop/          # btop.conf + themes/ghost-cyber.theme
│   ├── cava/          # config
│   ├── bat/           # config
│   ├── ncspot/        # config.toml
│   ├── eww/           # eww.yuck + eww.scss
│   ├── fastfetch/     # config.jsonc
│   ├── vscode/        # settings.json
│   ├── shell/         # .zshrc + .gitconfig
│   └── grub/          # theme.txt + select_*.png
└── wallpapers/        # Wallpapers cyber
```
