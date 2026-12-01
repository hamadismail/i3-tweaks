# ── prompt.zsh · Starship + transient prompt + terminal integration ──────────
#
#  While typing:                         After you press Enter, the scrollback
#  ┌─[ hamad@box ]─[ ~/code ]─[  main ]  keeps only a compact line:
#  └─❯ git push                          ❯ git push
#
#  Set CRIMSON_TRANSIENT=0 in local.zsh to keep full prompts in scrollback.

# ── terminal integration: window title + prompt marks ────────────────────────
# Title shows "~/dir" at the prompt and the running command otherwise
# (waybar shows it). OSC 133 marks let foot jump between prompts
# (Ctrl+Shift+Z / Ctrl+Shift+X) and select a command's output.
autoload -Uz add-zsh-hook
_crimson_title_precmd()  { print -Pn '\e]0;%~\a'; print -n '\e]133;A\e\\'; }
_crimson_title_preexec() { print -n "\e]0;${1[1,80]}\a"; print -n '\e]133;C\e\\'; }
add-zsh-hook precmd  _crimson_title_precmd
add-zsh-hook preexec _crimson_title_preexec

# Tell foot the current directory → new windows (Ctrl+Shift+N) open in it
_crimson_osc7() { print -n "\e]7;file://${HOST}${PWD// /%20}\e\\"; }
add-zsh-hook chpwd _crimson_osc7
_crimson_osc7

# ── prompt ───────────────────────────────────────────────────────────────────
if (( $+commands[starship] )); then
    eval "$(starship init zsh)"
else
    # Fallback with the same look, no dependencies
    autoload -Uz vcs_info
    zstyle ':vcs_info:git:*' formats '%F{#6e0a1b}─[%f%F{#ff2a4f} %b%f%F{#6e0a1b}]%f'
    add-zsh-hook precmd vcs_info
    PROMPT=$'\n''%F{#6e0a1b}┌─[%f %B%F{#e8e2e4}%n%f%b%F{#5c4f55}@%f%B%F{#ff2a4f}%m%f%b %F{#6e0a1b}]─[%f %B%F{#e8e2e4}%4~%f%b %F{#6e0a1b}]%f${vcs_info_msg_0_}'$'\n''%F{#6e0a1b}└─%f%(?.%F{#ff2a4f}.%F{#ff6b35})❯%f '
    RPROMPT='%(?..%F{#ff6b35}✗ %?%f )%F{#5c4f55}%*%f'
fi

# ── transient prompt ─────────────────────────────────────────────────────────
# Redraws the finished prompt as "❯ cmd" so scrollback stays clean.
# (Technique from romkatv's zsh transient-prompt recipe; handles Ctrl+C/Ctrl+D.)
if [[ "${CRIMSON_TRANSIENT:-1}" == 1 ]]; then
    # Keep any existing zle-line-init (Ubuntu's /etc/zsh/zshrc uses it to put
    # the terminal in keypad mode) by calling it first.
    _crimson_prev_line_init=""
    [[ "${widgets[zle-line-init]}" == user:* ]] && _crimson_prev_line_init="${widgets[zle-line-init]#user:}"

    _crimson_transient_line_init() {
        [[ -n "$_crimson_prev_line_init" ]] && "$_crimson_prev_line_init"
        emulate -L zsh
        [[ $CONTEXT == start ]] || return 0
        while true; do
            zle .recursive-edit
            local -i ret=$?
            [[ $ret == 0 && $KEYS == $'\4' ]] || break
            [[ -o ignore_eof ]] || exit 0
        done
        local saved_prompt=$PROMPT saved_rprompt=$RPROMPT
        PROMPT='%(?.%F{#ff2a4f}.%F{#ff6b35})❯%f '
        RPROMPT=''
        zle .reset-prompt
        PROMPT=$saved_prompt
        RPROMPT=$saved_rprompt
        if (( ret )); then
            zle .send-break
        else
            zle .accept-line
        fi
        return ret
    }
    zle -N zle-line-init _crimson_transient_line_init
fi

# ── smarter cd (zoxide): `cd foo` jumps to the best match, `cdi` picks with fzf
(( $+commands[zoxide] )) && eval "$(zoxide init zsh --cmd cd)"
