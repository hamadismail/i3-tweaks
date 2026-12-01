# ── keybinds.zsh ──────────────────────────────────────────────────────────────
#  ↑ / ↓            history search for what you've typed so far
#  Ctrl+R           fuzzy history (fzf)       Ctrl+T  fuzzy file → insert path
#  Alt+C            fuzzy cd                  Tab     fuzzy completion
#  Esc Esc          toggle `sudo` in front of the line (or the last command)
#  Ctrl+X Ctrl+E    edit the command in $EDITOR
#  Ctrl+Z           empty line: resume last job · otherwise: stash the line
#  Ctrl+← / →       jump words               Ctrl+Backspace / Ctrl+Del  kill word
#  Alt+.            insert last argument of previous command

bindkey -e

# Terminal keys (foot/alacritty/xterm sequences + terminfo where available)
typeset -gA _k=(
    up    "${terminfo[kcuu1]:-^[[A}"   down  "${terminfo[kcud1]:-^[[B}"
    home  "${terminfo[khome]:-^[[H}"   end   "${terminfo[kend]:-^[[F}"
    del   "${terminfo[kdch1]:-^[[3~}"  stab  "${terminfo[kcbt]:-^[[Z}"
)
bindkey "$_k[home]" beginning-of-line;   bindkey '^[[H' beginning-of-line
bindkey "$_k[end]"  end-of-line;         bindkey '^[[F' end-of-line
bindkey "$_k[del]"  delete-char;         bindkey '^[[3~' delete-char
bindkey "$_k[stab]" reverse-menu-complete
bindkey '^[[1;5C' forward-word           # Ctrl+→ (also accepts one suggested word)
bindkey '^[[1;5D' backward-word          # Ctrl+←
bindkey '^H'      backward-kill-word     # Ctrl+Backspace
bindkey '^[[3;5~' kill-word              # Ctrl+Delete
bindkey '^[.'     insert-last-word
bindkey '^U'      backward-kill-line

# History substring search on ↑/↓ and Ctrl+P/N
if (( $+widgets[history-substring-search-up] )); then
    bindkey "$_k[up]"   history-substring-search-up;   bindkey '^[[A' history-substring-search-up
    bindkey "$_k[down]" history-substring-search-down; bindkey '^[[B' history-substring-search-down
    bindkey '^[OA' history-substring-search-up;        bindkey '^[OB' history-substring-search-down
    bindkey '^P'   history-substring-search-up;        bindkey '^N'   history-substring-search-down
fi
unset _k

# Edit command line in $EDITOR
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line

# Esc Esc → toggle sudo
_crimson_sudo() {
    [[ -z "$BUFFER" ]] && BUFFER="$(fc -ln -1)"
    if [[ "$BUFFER" == sudo\ * ]]; then
        BUFFER="${BUFFER#sudo }"
    else
        BUFFER="sudo $BUFFER"
    fi
    CURSOR=$#BUFFER
}
zle -N _crimson_sudo
bindkey '\e\e' _crimson_sudo

# Ctrl+Z on an empty line → fg
_crimson_fg() {
    if [[ -z "$BUFFER" ]] && (( ${#jobstates} )); then
        BUFFER="fg"; zle accept-line
    else
        zle push-input          # stash the half-typed line; it comes back after the next command
    fi
}
zle -N _crimson_fg
bindkey '^Z' _crimson_fg
