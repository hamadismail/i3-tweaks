# ── options.zsh · history & shell behaviour ──────────────────────────────────

HISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history"
[[ -d "${HISTFILE:h}" ]] || mkdir -p "${HISTFILE:h}"
# Keep using the old history file if it exists and the new one doesn't
[[ ! -s "$HISTFILE" && -s "$HOME/.zsh_history" ]] && cp "$HOME/.zsh_history" "$HISTFILE"
HISTSIZE=100000
SAVEHIST=100000

setopt EXTENDED_HISTORY          # timestamps in history
setopt SHARE_HISTORY             # share across open terminals
setopt HIST_IGNORE_ALL_DUPS      # drop older duplicates
setopt HIST_IGNORE_SPACE         # " cmd" isn't saved (secrets!)
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY               # !! expands for review instead of running

setopt AUTO_CD                   # `..` or a dir name alone = cd
setopt AUTO_PUSHD PUSHD_IGNORE_DUPS PUSHD_SILENT   # `cd -<Tab>` shows dir stack
setopt INTERACTIVE_COMMENTS      # allow # comments at the prompt
setopt EXTENDED_GLOB GLOB_DOTS   # powerful globs, include dotfiles
setopt NO_BEEP
setopt NO_FLOW_CONTROL           # free Ctrl+S / Ctrl+Q
setopt COMBINING_CHARS
setopt PROMPT_SUBST

# Ctrl+W / Alt+Backspace stop at / . - _ (delete one path segment at a time)
WORDCHARS='*?[]~&;!#$%^(){}<>'

# Report time for commands running longer than 10s
REPORTTIME=10
TIMEFMT=$'\n%F{#5c4f55}── %J  %F{#ff2a4f}%*E%F{#5c4f55} real · %U user · %S sys · %MkB max%f'
