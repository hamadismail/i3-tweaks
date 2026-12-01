# ── completion.zsh · plugin loader, compinit, fzf-tab ────────────────────────
#
# Tab           fuzzy completion menu (fzf-tab) with live previews
# < / >         switch completion group (files / dirs / options…)
# Ctrl+Space    multi-select       / (in path)   accept and keep completing

# ── tiny plugin loader ────────────────────────────────────────────────────────
ZPLUGDIR="${XDG_DATA_HOME:-$HOME/.local/share}/zsh/plugins"

# zplug <user/repo> [file-to-source | fpath]
zplug() {
    local repo="$1" dir="$ZPLUGDIR/${1:t}"
    if [[ ! -d "$dir" ]]; then
        (( $+commands[git] )) || return 1
        print -P "%F{#ff2a4f}::%f fetching %B$repo%b"
        git clone --depth 1 --quiet "https://github.com/$repo" "$dir" || return 1
    fi
    if [[ "$2" == fpath ]]; then
        fpath=("$dir/src" $fpath)
        return
    fi
    local file="${2:-${1:t}.plugin.zsh}"
    [[ -r "$dir/$file" ]] && source "$dir/$file"
}

zplug-update() {
    local d
    for d in "$ZPLUGDIR"/*(N/); do
        print -P "%F{#ff2a4f}::%f updating %B${d:t}%b"
        git -C "$d" pull --ff-only --quiet
    done
    rm -f "$ZCOMPDUMP"*
    print -P "%F{#7bd88f}::%f done — restart the shell"
}

# ── completion definitions + compinit (re-scanned at most once a day) ─────────
zplug zsh-users/zsh-completions fpath
[[ -d "$HOME/.bun" ]] && fpath=("$HOME/.bun" $fpath)

ZCOMPDUMP="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump-$ZSH_VERSION"
[[ -d "${ZCOMPDUMP:h}" ]] || mkdir -p "${ZCOMPDUMP:h}"
autoload -Uz compinit
_stale=("$ZCOMPDUMP"(N.mh+24))
if [[ ! -s "$ZCOMPDUMP" || -n "$_stale" ]]; then
    compinit -i -d "$ZCOMPDUMP"
    { zcompile "$ZCOMPDUMP" } &!
else
    compinit -i -C -d "$ZCOMPDUMP"
fi
unset _stale
_comp_options+=(globdots)

# ── completion style ─────────────────────────────────────────────────────────
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/compcache"
zstyle ':completion:*' completer _extensions _complete _approximate
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' menu no                      # fzf-tab draws the menu
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' group-name ''
zstyle ':completion:*' special-dirs true
zstyle ':completion:*' squeeze-slashes true
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*:messages'     format '%F{#5c4f55}%d%f'
zstyle ':completion:*:warnings'     format '%F{#ff6b35}no matches: %d%f'
zstyle ':completion:*:corrections'  format '%F{#ffb347}%d (errors: %e)%f'
zstyle ':completion:*:git-checkout:*' sort false
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#) ([0-9a-z-]#)*=01;38;2;255;42;79=0=01'
zstyle ':completion:*:*:*:*:processes' command 'ps -u $USER -o pid,user,comm -w -w'

# ── fzf key bindings (Ctrl+R history, Ctrl+T files, Alt+C dirs) ───────────────
# Loaded before fzf-tab so fzf-tab owns the Tab key.
if (( $+commands[fzf] )); then
    source <(fzf --zsh 2>/dev/null) 2>/dev/null \
        || { [[ -r /usr/share/doc/fzf/examples/key-bindings.zsh ]] && source /usr/share/doc/fzf/examples/key-bindings.zsh; }

    # ── fzf-tab: completion menu → fzf, with previews ─────────────────────────
    zplug Aloxaf/fzf-tab
    zstyle ':fzf-tab:*' use-fzf-default-opts yes
    zstyle ':fzf-tab:*' fzf-flags --height=45% --border=rounded --bind=ctrl-space:toggle+down
    zstyle ':fzf-tab:*' switch-group '<' '>'
    zstyle ':fzf-tab:*' continuous-trigger '/'
    zstyle ':fzf-tab:*' prefix ''
    zstyle ':fzf-tab:*' fzf-min-height 12

    _ls_preview='eza -1 --icons=always --color=always --group-directories-first $realpath 2>/dev/null || ls -1 --color=always $realpath'
    _file_preview='if [[ -d $realpath ]]; then eza -1 --icons=always --color=always --group-directories-first $realpath; else bat --color=always --style=numbers --line-range :120 $realpath 2>/dev/null || batcat --color=always --style=numbers --line-range :120 $realpath 2>/dev/null || head -120 $realpath; fi'
    zstyle ':fzf-tab:complete:(cd|z|pushd|eza|ls|rmdir):*' fzf-preview "$_ls_preview"
    zstyle ':fzf-tab:complete:(nvim|vim|vi|bat|batcat|cat|less|code|cp|mv|rm|chmod|source):*' fzf-preview "$_file_preview"
    zstyle ':fzf-tab:complete:(kill|ps):argument-rest' fzf-preview \
        '[[ $group == "[process ID]" ]] && ps --pid=$word -o cmd --no-headers -w -w'
    zstyle ':fzf-tab:complete:(kill|ps):argument-rest' fzf-flags --preview-window=down:3:wrap
    zstyle ':fzf-tab:complete:systemctl-*:*' fzf-preview 'SYSTEMD_COLORS=1 systemctl status $word'
    zstyle ':fzf-tab:complete:git-(add|diff|restore):*' fzf-preview 'git diff --color=always -- $word'
    zstyle ':fzf-tab:complete:git-log:*' fzf-preview 'git log --color=always --oneline -15 $word'
    zstyle ':fzf-tab:complete:git-(checkout|switch):*' fzf-preview \
        'git log --color=always --oneline --graph -15 $word 2>/dev/null'
    zstyle ':fzf-tab:complete:(-command-|-parameter-|-brace-parameter-|export|unset|expand):*' fzf-preview 'echo ${(P)word}'
    zstyle ':fzf-tab:complete:man:*' fzf-preview 'man $word 2>/dev/null | head -40'
    unset _ls_preview _file_preview
fi
