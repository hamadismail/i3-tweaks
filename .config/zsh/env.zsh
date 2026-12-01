# ── env.zsh · PATH, environment, language toolchains ─────────────────────────

typeset -U path PATH fpath           # keep entries unique
path=("$HOME/bin" "$HOME/.local/bin" "/usr/local/bin" $path)

export LANG="${LANG:-en_US.UTF-8}"
export EDITOR="nvim"
export VISUAL="$EDITOR"
export PAGER="less"
export LESS="-R --mouse --use-color -Dd+r -Du+y -DP+k"
export LESSHISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/less_history"

# Input method (IBus / Avro)
export GTK_IM_MODULE=ibus
export QT_IM_MODULE=ibus
export XMODIFIERS=@im=ibus

# man pages through bat (Ubuntu names it batcat)
for _bat in bat batcat; do
    (( $+commands[$_bat] )) && { export MANPAGER="sh -c 'col -bx | $_bat -l man -p'"; export MANROFFOPT="-c"; break; }
done
unset _bat
export BAT_THEME="ansi"

# eza / ls colors in the Crimson palette (also used by completion menus)
export EZA_COLORS="di=1;38;2;255;42;79:ex=38;2;123;216;143:ln=38;2;92;207;230:da=38;2;139;125;131:uu=38;2;139;125;131:sn=38;2;232;226;228:sb=38;2;139;125;131"
export LS_COLORS="di=1;38;2;255;42;79:ln=38;2;92;207;230:ex=38;2;123;216;143:fi=38;2;232;226;228:or=38;2;255;107;53:*.md=38;2;255;179;71:*.json=38;2;255;179;71:*.zip=38;2;255;106;193:*.tar=38;2;255;106;193:*.gz=38;2;255;106;193"

# fzf: Crimson look shared by Ctrl+R, Ctrl+T, Alt+C and fzf-tab
export FZF_DEFAULT_OPTS="
  --height=50% --layout=reverse --border=rounded --info=inline-right
  --prompt='❯ ' --pointer='▌' --marker='+' --separator='─' --scrollbar='│'
  --color=bg+:#1f1f27,bg:-1,gutter:-1,spinner:#ff2a4f,hl:#ff2a4f
  --color=fg:#c8c0c3,header:#ff6b35,info:#5c4f55,pointer:#ff2a4f
  --color=marker:#ff2a4f,fg+:#ffffff,prompt:#ff2a4f,hl+:#ff5c77
  --color=border:#2b1218,label:#ff2a4f,query:#e8e2e4,separator:#2b1218"
if   (( $+commands[fd] ));     then _fd=fd
elif (( $+commands[fdfind] )); then _fd=fdfind
fi
if [[ -n "$_fd" ]]; then
    export FZF_DEFAULT_COMMAND="$_fd --type f --hidden --follow --exclude .git"
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_ALT_C_COMMAND="$_fd --type d --hidden --follow --exclude .git"
fi
unset _fd
export FZF_CTRL_T_OPTS="--preview '([[ -d {} ]] && eza -1 --icons=always --color=always {}) || bat --color=always --style=numbers --line-range :200 {} 2>/dev/null || cat {}'"
export FZF_ALT_C_OPTS="--preview 'eza -1 --icons=always --color=always {}'"
export FZF_CTRL_R_OPTS="--header 'history · Ctrl+Y copies' --bind 'ctrl-y:execute-silent(echo -n {2..} | wl-copy)+abort'"

# ── Node (nvm, lazy) · Bun · pnpm ─────────────────────────────────────────────
# nvm.sh adds ~300ms to every shell. Instead put the default Node on PATH now
# and only load nvm itself the first time you type `nvm`.
export NVM_DIR="$HOME/.nvm"
if [[ -d "$NVM_DIR/versions/node" ]]; then
    _def="$(<"$NVM_DIR/alias/default" 2>/dev/null)"; _def="${_def#v}"
    _bins=("$NVM_DIR"/versions/node/v${_def}*/bin(N/nOn))
    (( $#_bins )) || _bins=("$NVM_DIR"/versions/node/*/bin(N/nOn))
    (( $#_bins )) && path=("$_bins[1]" $path)
    unset _def _bins
fi
if [[ -s "$NVM_DIR/nvm.sh" ]]; then
    nvm() {
        unfunction nvm
        source "$NVM_DIR/nvm.sh"
        [[ -s "$NVM_DIR/bash_completion" ]] && source "$NVM_DIR/bash_completion"
        nvm "$@"
    }
fi

export BUN_INSTALL="$HOME/.bun"
[[ -d "$BUN_INSTALL/bin" ]] && path=("$BUN_INSTALL/bin" $path)

export PNPM_HOME="$HOME/.local/share/pnpm"
[[ -d "$PNPM_HOME" ]] && path=("$PNPM_HOME" $path)

# Rust / Go, if present
[[ -d "$HOME/.cargo/bin" ]] && path=("$HOME/.cargo/bin" $path)
[[ -d "$HOME/go/bin" ]]     && path=("$HOME/go/bin" $path)
