# ── plugins.zsh · suggestions, highlighting, history search ──────────────────
# Order matters: autosuggestions → syntax-highlighting → history-substring-search

# Fish-style ghost suggestions from history + completions.
#   →  / End / Ctrl+E   accept     Ctrl+→ / Alt+F   accept one word
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=40
ZSH_AUTOSUGGEST_USE_ASYNC=1
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#5c4f55'
zplug zsh-users/zsh-autosuggestions

# Live syntax colors while typing (Crimson palette)
ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets)
typeset -gA ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[default]='fg=#e8e2e4'
ZSH_HIGHLIGHT_STYLES[command]='fg=#ff2a4f,bold'
ZSH_HIGHLIGHT_STYLES[precommand]='fg=#ff2a4f,italic'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=#ff5c77'
ZSH_HIGHLIGHT_STYLES[alias]='fg=#ff2a4f'
ZSH_HIGHLIGHT_STYLES[suffix-alias]='fg=#ff2a4f,underline'
ZSH_HIGHLIGHT_STYLES[function]='fg=#ff5c77'
ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=#ff6ac1'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#ff6b35,underline'
ZSH_HIGHLIGHT_STYLES[commandseparator]='fg=#8b7d83'
ZSH_HIGHLIGHT_STYLES[redirection]='fg=#ffb347'
ZSH_HIGHLIGHT_STYLES[path]='fg=#e8e2e4,underline'
ZSH_HIGHLIGHT_STYLES[path_prefix]='fg=#8b7d83,underline'
ZSH_HIGHLIGHT_STYLES[globbing]='fg=#ff6ac1'
ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg=#c8c0c3'
ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg=#c8c0c3'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#ffb347'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#ffb347'
ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]='fg=#ffb347'
ZSH_HIGHLIGHT_STYLES[back-quoted-argument]='fg=#ff6ac1'
ZSH_HIGHLIGHT_STYLES[dollar-double-quoted-argument]='fg=#5ccfe6'
ZSH_HIGHLIGHT_STYLES[assign]='fg=#5ccfe6'
ZSH_HIGHLIGHT_STYLES[comment]='fg=#5c4f55,italic'
ZSH_HIGHLIGHT_STYLES[arg0]='fg=#ff2a4f'
ZSH_HIGHLIGHT_STYLES[bracket-level-1]='fg=#ff2a4f,bold'
ZSH_HIGHLIGHT_STYLES[bracket-level-2]='fg=#ffb347,bold'
ZSH_HIGHLIGHT_STYLES[bracket-level-3]='fg=#5ccfe6,bold'
ZSH_HIGHLIGHT_STYLES[bracket-error]='fg=#ff6b35,bold,underline'
zplug zsh-users/zsh-syntax-highlighting

# Type part of a command, then ↑/↓ to cycle through matching history
HISTORY_SUBSTRING_SEARCH_HIGHLIGHT_FOUND='bg=#6e0a1b,fg=#ffffff,bold'
HISTORY_SUBSTRING_SEARCH_HIGHLIGHT_NOT_FOUND='bg=#ff6b35,fg=#0b0b0e,bold'
HISTORY_SUBSTRING_SEARCH_ENSURE_UNIQUE=1
zplug zsh-users/zsh-history-substring-search

# Ubuntu/Debian: suggest the package when a command is missing
[[ -r /etc/zsh_command_not_found ]] && source /etc/zsh_command_not_found
