# ┌────────────────────────────────────────────────────────────────────────────┐
# │  ~/.zshrc · "Crimson"                                                      │
# │  Author : Hamad Ismail (@hamadismail)                                      │
# │                                                                            │
# │  The real config lives in ~/.config/zsh/ — one topic per file:             │
# │    env · options · completion · plugins · keybinds · aliases · functions   │
# │    · prompt                                                                │
# │  Personal, machine-only bits → ~/.config/zsh/local.zsh (git-ignored)       │
# │                                                                            │
# │  Plugins are fetched automatically on first start (needs git).             │
# │  Update them with `zplug-update`. Startup time: `zsh-bench` (function).    │
# └────────────────────────────────────────────────────────────────────────────┘

ZDOTCFG="${XDG_CONFIG_HOME:-$HOME/.config}/zsh"

for _part in env options completion plugins keybinds aliases functions prompt local; do
    [[ -r "$ZDOTCFG/$_part.zsh" ]] && source "$ZDOTCFG/$_part.zsh"
done
unset _part
