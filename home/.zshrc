# ~/.zshrc — shared between Arch and macOS.
# Machine-specific settings and secrets (tokens, work certs, etc.) go in
# ~/.zshrc.local, which is sourced at the end and never synced by cp.sh.

setopt autocd

# ----------------------------
# PATH
# ----------------------------
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi
typeset -U path PATH
path+=("$HOME/.local/bin")

export EDITOR=vim
export VISUAL=vim
export DEFAULT_USER="$(whoami)"

# ----------------------------
# Vi mode (before plugins so their bindings land in the vi keymaps)
# ----------------------------
bindkey -v
export KEYTIMEOUT=1
# Keep a few emacs conveniences in insert mode
bindkey -M viins '^A' beginning-of-line '^E' end-of-line '^W' backward-kill-word
bindkey -M viins '^?' backward-delete-char '^H' backward-delete-char
# `v` in normal mode opens the current command line in $EDITOR
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey -M vicmd 'v' edit-command-line

eval "$(starship init zsh)"

# ----------------------------
# Antigen (runs compinit itself during `antigen apply`)
# ----------------------------
source "$HOME/antigen.zsh"

antigen bundle zsh-users/zsh-completions
antigen bundle zsh-users/zsh-autosuggestions
antigen bundle zsh-users/zsh-history-substring-search
antigen bundle djui/alias-tips
antigen bundle ohmyzsh/ohmyzsh plugins/git
antigen bundle zsh-users/zsh-syntax-highlighting   # keep last

antigen apply

# Autosuggest / history search
bindkey '^P' autosuggest-accept
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down
bindkey -M vicmd 'k' history-substring-search-up
bindkey -M vicmd 'j' history-substring-search-down

# ----------------------------
# History
# ----------------------------
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt HIST_FIND_NO_DUPS HIST_IGNORE_DUPS HIST_IGNORE_SPACE HIST_SAVE_NO_DUPS
setopt INC_APPEND_HISTORY

# ----------------------------
# Tools (each one is skipped if not installed)
# ----------------------------

# fzf: Ctrl-R history, Ctrl-T files, Alt-C cd. fd for listing, bat for previews.
if command -v fzf >/dev/null; then
  source <(fzf --zsh)
  if command -v fd >/dev/null; then
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
  fi
  if command -v bat >/dev/null; then
    export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:300 {}'"
  fi
fi

# zoxide: `z foo` jumps to the best match, `zi` picks with fzf
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"

# bat: syntax-highlighted cat and man pages
if command -v bat >/dev/null; then
  export MANPAGER="sh -c 'col -bx | bat -l man -p'"
  export MANROFFOPT="-c"
  alias cat='bat --paging=never'
fi

# eza: ls with git status and icons-free tree
if command -v eza >/dev/null; then
  alias ls='eza --group-directories-first'
  alias ll='eza -lah --git --group-directories-first'
  alias lt='eza --tree --level=2 --git-ignore'
else
  alias ls='ls --color=auto'
  alias ll='ls -lah --color=auto'
fi

command -v lazygit >/dev/null && alias lg='lazygit'
command -v rbenv   >/dev/null && eval "$(rbenv init - zsh)"

# ----------------------------
# Aliases
# ----------------------------
alias fm='yazi'
alias grep='grep --color=auto'
alias diff='diff --color=auto'
alias ranger='ranger --choosedir=$HOME/.rangerdir; LASTDIR=`cat $HOME/.rangerdir`; cd "$LASTDIR"'
alias ta='tmux a -t'
alias tn='tmux new -s'
alias tl='tmux list-sessions'
alias dc='docker'
alias nb='newsboat'
alias v='vim'
alias reload-shell='source ~/.zshrc'
alias :q='exit'

if [[ $OSTYPE == linux* ]]; then
  alias xl='xrdb -load ~/.Xresources'
  alias cbg='feh --bg-scale /media/background/$(ls /media/background | shuf -n 1)'
fi

# ----------------------------
# Node (nvm) — lazy-loaded
# ----------------------------
# Sourcing nvm.sh costs ~500ms, so only do it when `nvm` is actually run.
# node/npm/npx come from nvm's `default` alias, put on PATH below without nvm.
export NVM_DIR="$HOME/.nvm"
nvm() {
  unset -f nvm
  local nvm_sh="$NVM_DIR/nvm.sh"
  [[ -s $nvm_sh ]] || nvm_sh="${HOMEBREW_PREFIX:-/opt/homebrew}/opt/nvm/nvm.sh"
  [[ -s $nvm_sh ]] && source "$nvm_sh"
  [[ -s "$NVM_DIR/bash_completion" ]] && source "$NVM_DIR/bash_completion"
  nvm "$@"
}

# Follows alias chains (default -> lts/* -> lts/jod -> v22.x). Nothing pinned.
_nvm_default_bin() {
  local target="" hop
  [[ -r "$NVM_DIR/alias/default" ]] || return 1
  target="$(<"$NVM_DIR/alias/default")"
  for hop in 1 2 3 4 5; do
    [[ -r "$NVM_DIR/alias/$target" ]] || break
    target="$(<"$NVM_DIR/alias/$target")"
  done
  [[ -n $target ]] || return 1
  [[ ${target#v} == $target ]] && target="v$target"
  [[ -d "$NVM_DIR/versions/node/$target/bin" ]] || return 1
  print -r -- "$NVM_DIR/versions/node/$target/bin"
}

if [[ -d $NVM_DIR/versions/node ]]; then
  if _bin="$(_nvm_default_bin)"; then
    path=("$_bin" $path)
  else
    print -u2 "zshrc: nvm default alias unresolved; run 'nvm alias default <version>'"
  fi
  unset _bin
fi

# ----------------------------
# Machine-local overrides (not tracked)
# ----------------------------
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local
