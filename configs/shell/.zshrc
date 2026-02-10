# ============================================================
# Powerlevel10k instant prompt (doit rester tout en haut)
# ============================================================
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Désactive les messages p10k (on utilise Starship)
typeset -g POWERLEVEL9K_INSTANT_PROMPT=quiet

# ============================================================
# Curseur intelligent (Ghostty compatible)
# ============================================================
# Insert = barre | Normal (vi) = bloc
function zle-keymap-select {
  if [[ $KEYMAP == vicmd ]]; then
    echo -ne '\e[2 q'   # block
  else
    echo -ne '\e[6 q'   # bar
  fi
}
zle -N zle-keymap-select

# Curseur barre par défaut
echo -ne '\e[6 q'

# ============================================================
# Oh My Zsh
# ============================================================
export ZSH="$HOME/.oh-my-zsh"

# Performance / completion
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path ~/.zsh/cache
DISABLE_UNTRACKED_FILES_DIRTY="true"

# History
HISTSIZE=50000
SAVEHIST=50000
HISTFILE=~/.zsh_history
setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS INC_APPEND_HISTORY

# Plugins
plugins=(
  git
  sudo
  command-not-found
  history
  docker
  docker-compose
  zsh-autosuggestions
  zsh-syntax-highlighting
)

source $ZSH/oh-my-zsh.sh

# ============================================================
# zsh-syntax-highlighting - Ghost in the Shell // Cyber
# ============================================================
typeset -A ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[command]='fg=#00ff41,bold'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=#00ff41,bold'
ZSH_HIGHLIGHT_STYLES[alias]='fg=#00e5ff,bold'
ZSH_HIGHLIGHT_STYLES[function]='fg=#00e5ff'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#ff003c'
ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=#b967ff,bold'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#ffd700'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#ffd700'
ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]='fg=#ffd700'
ZSH_HIGHLIGHT_STYLES[path]='fg=#00e5ff,underline'
ZSH_HIGHLIGHT_STYLES[globbing]='fg=#ff00ff'
ZSH_HIGHLIGHT_STYLES[commandseparator]='fg=#b967ff'
ZSH_HIGHLIGHT_STYLES[redirection]='fg=#ff00ff'
ZSH_HIGHLIGHT_STYLES[arg0]='fg=#00ff41'
ZSH_HIGHLIGHT_STYLES[default]='fg=#a8c0c8'
ZSH_HIGHLIGHT_STYLES[comment]='fg=#3d5466'

# ============================================================
# Starship prompt (unique prompt actif)
# ============================================================
eval "$(starship init zsh)"
export PATH="$HOME/.local/bin:$HOME/.npm-global/bin:$PATH"

# ============================================================
# Outils modernes (bat, eza, fd, rg, delta, zoxide, fzf)
# ============================================================

# bat (coloration syntaxique)
alias cat='batcat --paging=never'
alias bat='batcat'

# eza (ls moderne)
alias ls='eza --icons'
alias ll='eza -la --icons --git'
alias la='eza -a --icons'
alias tree='eza --tree --icons'

# fd (find moderne)
alias fd='fdfind'

# delta (configure dans ~/.gitconfig)

# zoxide (cd intelligent)
eval "$(zoxide init zsh)"

# lazydocker / lazygit
alias lzd='lazydocker'
alias lzg='lazygit'

# fzf (fuzzy finder) - Ghost in the Shell // Cyber
export FZF_DEFAULT_OPTS="
  --color=bg+:#1a1f2e,bg:#0a0e14,fg:#a8c0c8,fg+:#00ff41
  --color=hl:#00e5ff,hl+:#00ff41,info:#b967ff,marker:#00ff41
  --color=prompt:#00ff41,spinner:#00e5ff,pointer:#ff003c,header:#00e5ff
  --color=border:#1a1f2e,separator:#1a1f2e
  --border=sharp --margin=0,1 --padding=0,1
  --preview-window=right:50%:wrap
"
export FZF_CTRL_T_OPTS="--preview 'batcat --color=always --style=numbers --line-range=:200 {} 2>/dev/null || eza --icons --color=always {}'"
export FZF_ALT_C_OPTS="--preview 'eza --tree --icons --color=always --level=2 {}'"
source /usr/share/doc/fzf/examples/key-bindings.zsh
source /usr/share/doc/fzf/examples/completion.zsh

# ============================================================
# Ghostty shell integration
# ============================================================
if [[ -n "$GHOSTTY_RESOURCES_DIR" ]]; then
  source "$GHOSTTY_RESOURCES_DIR/shell-integration/zsh/ghostty-integration"
fi

# ============================================================
# Fastfetch at launch
# ============================================================
if [[ -z "$VSCODE_SHELL_INTEGRATION" ]]; then
  fastfetch
fi
