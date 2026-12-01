#
# ~/.bashrc · "Crimson"   (zsh is the main shell; this keeps bash pleasant)
#

# Non-interactive shells: stop here
[[ $- != *i* ]] && return

export PATH="$HOME/.local/bin:$PATH"
export EDITOR='nvim'
HISTSIZE=20000
HISTFILESIZE=40000
HISTCONTROL=ignoreboth:erasedups
shopt -s histappend checkwinsize autocd 2>/dev/null

# Input method (IBus / Avro)
export GTK_IM_MODULE=ibus
export XMODIFIERS=@im=ibus
export QT_IM_MODULE=ibus

if command -v eza >/dev/null; then
    alias ls='eza --icons=auto --group-directories-first'
    alias ll='eza -l --icons=auto --group-directories-first --git'
    alias la='eza -la --icons=auto --group-directories-first --git'
else
    alias ls='ls --color=auto'
    alias ll='ls -lah --color=auto'
fi
alias grep='grep --color=auto'
command -v batcat >/dev/null && ! command -v bat >/dev/null && alias bat='batcat'

[[ -f /usr/share/bash-completion/bash_completion ]] && . /usr/share/bash-completion/bash_completion
command -v zoxide >/dev/null && eval "$(zoxide init bash --cmd cd)"
command -v fzf >/dev/null && eval "$(fzf --bash 2>/dev/null)"

if command -v starship >/dev/null; then
    eval "$(starship init bash)"
else
    PS1='\[\e[38;2;110;10;27m\]┌─[\[\e[38;2;232;226;228m\]\u\[\e[38;2;92;79;85m\]@\[\e[38;2;255;42;79m\]\h\[\e[38;2;110;10;27m\]]─[\[\e[38;2;232;226;228m\]\w\[\e[38;2;110;10;27m\]]\n└─\[\e[38;2;255;42;79m\]❯\[\e[0m\] '
fi
