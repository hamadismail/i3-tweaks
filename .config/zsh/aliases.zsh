# ── aliases.zsh ───────────────────────────────────────────────────────────────

# Ubuntu ships some tools under other names
(( $+commands[batcat] && ! $+commands[bat] )) && alias bat='batcat'
(( $+commands[fdfind] && ! $+commands[fd] ))  && alias fd='fdfind'

# Listing (eza with icons, git status column, relative times)
if (( $+commands[eza] )); then
    alias ls='eza --icons=auto --group-directories-first'
    alias l='eza -l --icons=auto --group-directories-first --git --no-user --time-style=relative'
    alias ll='eza -l --icons=auto --group-directories-first --git --time-style=relative'
    alias la='eza -la --icons=auto --group-directories-first --git --time-style=relative'
    alias lt='eza --tree --level=2 --icons=auto --git-ignore'
    alias ltt='eza --tree --level=4 --icons=auto --git-ignore'
else
    alias ls='ls --color=auto --group-directories-first'
    alias l='ls -lh'
    alias ll='ls -lah'
    alias la='ls -A'
fi
(( $+commands[bat] || $+commands[batcat] )) && alias cat='bat --paging=never --style=plain'

# Safety & defaults
alias cp='cp -iv'
alias mv='mv -iv'
alias rm='rm -I'
alias mkdir='mkdir -pv'
alias grep='grep --color=auto'
alias diff='diff --color=auto'
alias ip='ip -color=auto'
alias df='df -h'
alias du='du -h'
alias free='free -h'

# Navigation (AUTO_CD makes `..` work on its own; these are shorter)
alias ...='cd ../..'
alias ....='cd ../../..'
alias -- -='cd -'
alias d='dirs -v | head -10'          # then `cd -3` to jump

# Shortcuts
alias c='clear'
alias q='exit'
alias v='nvim'
alias e='$EDITOR'
alias ff='fastfetch'
alias top='btop'
alias h='history 1 | tail -40'
alias path='print -l $path'
alias ports='ss -tulnp'
alias myip='curl -s https://ifconfig.me; echo'
alias wcopy='wl-copy'
alias wpaste='wl-paste'
alias please='sudo $(fc -ln -1)'
alias vlc='flatpak run org.videolan.VLC'

# Config edits
alias zshconf='$EDITOR ~/.config/zsh'
alias swayconf='$EDITOR ~/.config/sway/config.d'
alias barconf='$EDITOR ~/.config/waybar'
alias footconf='$EDITOR ~/.config/foot/foot.ini'
alias starconf='$EDITOR ~/.config/starship.toml'
alias reload='exec zsh'
alias keys='~/.config/sway/scripts/keybinds.sh'

# Git
alias g='git'
alias gs='git status -sb'
alias gst='git status'
alias ga='git add'
alias gaa='git add --all'
alias gap='git add --patch'
alias gc='git commit -v'
alias gcm='git commit -m'
alias gca='git commit -v --amend'
alias gco='git checkout'
alias gcb='git checkout -b'
alias gsw='git switch'
alias gb='git branch -vv'
alias gd='git diff'
alias gds='git diff --staged'
alias gl='git pull'
alias gp='git push'
alias gpf='git push --force-with-lease'
alias gf='git fetch --all --prune'
alias grb='git rebase'
alias gsta='git stash push'
alias gstp='git stash pop'
alias glog="git log --graph --pretty=format:'%C(#ff2a4f)%h%Creset %C(#e8e2e4)%s%Creset %C(#5c4f55)(%cr) <%an>%Creset%C(#ff6b35)%d%Creset' --abbrev-commit"
(( $+commands[lazygit] )) && alias lg='lazygit'

# Foot's terminfo isn't on most servers: present as xterm over ssh
[[ "$TERM" == foot* ]] && alias ssh='TERM=xterm-256color ssh'

# Suffix aliases: type a file name to open it
alias -s {md,txt,json,yaml,yml,toml,conf,ini,log}='$EDITOR'
alias -s {png,jpg,jpeg,webp,gif}='xdg-open'
alias -s {mp4,mkv,webm,mp3,flac}='mpv'
