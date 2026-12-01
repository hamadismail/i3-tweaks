# ── functions.zsh ─────────────────────────────────────────────────────────────

# mkdir + cd
mkcd() { mkdir -p -- "$1" && cd -- "$1"; }

# cd up N levels:  up 3
up() { cd "$(printf '../%.0s' {1..${1:-1}})"; }

# fuzzy-cd into any sub-directory (with tree preview)
fcd() {
    local dir
    dir="$(find "${1:-.}" -type d -not -path '*/.git*' -not -path '*/node_modules*' 2>/dev/null \
        | fzf --preview 'eza -1 --icons=always --color=always {} 2>/dev/null || ls {}')" && cd -- "$dir"
}

# fuzzy-open a file in $EDITOR
fe() {
    local files
    files=("${(@f)$(fzf -m --preview 'bat --color=always --style=numbers --line-range :200 {} 2>/dev/null || batcat --color=always --line-range :200 {} 2>/dev/null || cat {}')}")
    [[ -n "$files" ]] && "$EDITOR" -- "${files[@]}"
}

# fuzzy-kill processes:  fkill [signal]
fkill() {
    local pids
    pids="$(ps -eo pid,user,%cpu,%mem,comm --sort=-%cpu | sed 1d \
        | fzf -m --header='select process(es) to kill · Tab = multi' | awk '{print $1}')"
    [[ -n "$pids" ]] && echo "$pids" | xargs kill -"${1:-15}" && print -P "%F{#ff2a4f}killed%f $pids"
}

# fuzzy git branch checkout (local + remote)
fbr() {
    local branch
    branch="$(git branch --all --sort=-committerdate --format='%(refname:short)' | grep -v HEAD \
        | fzf --preview 'git log --color=always --oneline --graph -20 {}')" || return
    git switch "${branch#origin/}" 2>/dev/null || git switch -c "${branch#origin/}" --track "$branch"
}

# extract any archive:  x file.tar.gz
x() {
    [[ -f "$1" ]] || { echo "x: no such file: $1"; return 1; }
    case "${1:l}" in
        *.tar.bz2|*.tbz2) tar xjf "$1" ;;
        *.tar.gz|*.tgz)   tar xzf "$1" ;;
        *.tar.xz|*.txz)   tar xJf "$1" ;;
        *.tar.zst)        tar --zstd -xf "$1" ;;
        *.tar)            tar xf "$1" ;;
        *.bz2)            bunzip2 "$1" ;;
        *.gz)             gunzip "$1" ;;
        *.xz)             unxz "$1" ;;
        *.zst)            unzstd "$1" ;;
        *.zip|*.jar)      unzip "$1" ;;
        *.rar)            unrar x "$1" ;;
        *.7z)             7z x "$1" ;;
        *)                echo "x: unknown archive type: $1"; return 1 ;;
    esac
}

# quick backup copy:  bak file → file.bak-20261201-1402
bak() { cp -av -- "$1" "$1.bak-$(date +%Y%m%d-%H%M)"; }

# serve the current directory over HTTP:  serve [port]
serve() { print -P "%F{#ff2a4f}serving%f $PWD on http://localhost:${1:-8000}"; python3 -m http.server "${1:-8000}"; }

# cheat sheets / weather (online)
cheat()   { curl -s "https://cheat.sh/$*"; }
weather() { curl -s "https://wttr.in/${1:-}?format=v2"; }

# measure shell startup time
zsh-bench() {
    local TIMEFMT='%E'
    repeat 5 { time zsh -i -c exit; }
}

# the color palette, for reference
palette() {
    local -A c=(bg 0b0b0e surface 17171d border 2b1218 muted 5c4f55 text e8e2e4
                crimson ff2a4f dim c4122f deep 6e0a1b ember ff6b35 amber ffb347 mint 7bd88f)
    local k
    for k in bg surface border muted text crimson dim deep ember amber mint; do
        local h=$c[$k]
        printf '\e[48;2;%d;%d;%dm      \e[0m  #%s  %s\n' 0x${h:0:2} 0x${h:2:2} 0x${h:4:2} "$h" "$k"
    done
}
