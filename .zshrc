# ┌────────────────────────────────────────────────────────────────────────────┐
# │  Zsh Configuration (.zshrc)                                                │
# │  Author  : Hamad Ismail (@hamadismail)                                     │
# │  Mail    : hamad.ismail.gub@gmail.com                                      │
# └────────────────────────────────────────────────────────────────────────────┘

# Ensure user local binaries are in PATH
export PATH="$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH"

# Path to your Oh My Zsh installation
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="robbyrussell"

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
plugins=(
    git
    zsh-autosuggestions
    zsh-syntax-highlighting
)

if [[ -f "$ZSH/oh-my-zsh.sh" ]]; then
    source "$ZSH/oh-my-zsh.sh"
fi

# ==============================================================================
# Environment Variables & Input Method (IBus / Avro)
# ==============================================================================
export LANG=en_US.UTF-8
export EDITOR='nvim'
export GTK_IM_MODULE=ibus
export XMODIFIERS=@im=ibus
export QT_IM_MODULE=ibus

# ==============================================================================
# Aliases & Shortcuts
# ==============================================================================
alias ls='ls --color=auto'
alias ll='ls -lah --color=auto'
alias la='ls -A --color=auto'
alias grep='grep --color=auto'
alias df='df -h'
alias free='free -m'

# Quick Config Edit Shortcuts
alias i3conf='$EDITOR ~/.config/i3/config'
alias polyconf='$EDITOR ~/.config/polybar/config.ini'
alias picomconf='$EDITOR ~/.config/picom/picom.conf'
alias alaconf='$EDITOR ~/.config/alacritty/alacritty.toml'
alias zshconf='$EDITOR ~/.zshrc'

# Create a Permanent Shortcut Alias For VLC (Flatpak)
alias vlc="flatpak run org.videolan.VLC"

# ==============================================================================
# Node Version Manager (NVM)
# ==============================================================================
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"                   # Loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion" # Loads nvm bash_completion

# ==============================================================================
# Bun JavaScript Runtime & Completions
# ==============================================================================
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# ==============================================================================
# pnpm Package Manager
# ==============================================================================
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac

# ==============================================================================
# Antigravity CLI & Local Binaries
# ==============================================================================
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) export PATH="$HOME/.local/bin:$PATH" ;;
esac

# ==============================================================================
# Oh My Posh Prompt Initialization
# ==============================================================================
if command -v oh-my-posh >/dev/null 2>&1; then
    POSH_THEME="kali"
    if [[ -f "$HOME/.cache/oh-my-posh/themes/$POSH_THEME.omp.json" ]]; then
        eval "$(oh-my-posh init zsh --config "$HOME/.cache/oh-my-posh/themes/$POSH_THEME.omp.json")"
    else
        eval "$(oh-my-posh init zsh)"
    fi
fi
