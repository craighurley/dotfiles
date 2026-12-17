SHELL=/bin/zsh

#
# source
#
source ~/.functions
source ~/.path
source ~/.exports
source ~/.aliases
[[ -f "$HOME/.extra" ]] && source "$HOME/.extra"

# Make $HOSTNAME available for zsh
HOSTNAME=$HOST

# Update path to custom completors
FPATH="$(brew --prefix)/share/zsh/site-functions:${FPATH}"

# autocomplete and correct case
autoload bashcompinit && bashcompinit
autoload -Uz compinit && compinit
autoload -U select-word-style && select-word-style bash

zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'
zstyle ':completion:*' insert-tab false
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*:*:make:*' tag-order 'targets'
# zstyle ':completion:*' list-dirs-first true
# zstyle ':completion:*:matches' group 'yes'
# zstyle ':completion:*' group-name ''

#
# Options
#
unsetopt beep
setopt glob_dots
setopt noautomenu
setopt EXTENDED_HISTORY
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_FIND_NO_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
setopt HIST_SAVE_NO_DUPS
setopt HIST_VERIFY
setopt INC_APPEND_HISTORY

#
# Bindings
#
bindkey -e

no-op() { return 0; }
zle -N no-op

# Use already typed to search history
bindkey "^[[A" history-beginning-search-backward
bindkey "^[[B" history-beginning-search-forward
bindkey ^R history-incremental-search-backward

# Delete from char forward/backward
bindkey "^K" kill-line
bindkey "^U" backward-kill-line

# # Delete
# bindkey "^[[3~" delete-char
bindkey '^[[3;3~' kill-word

# Home/end
bindkey "^[[H" beginning-of-line
bindkey "^[[F" end-of-line

# Unbind shift left/right
bindkey '^[[1;2D' no-op
bindkey '^[[1;2C' no-op

# Unbind shift+alt -
bindkey '^[_' no-op

# page up/down
# bindkey '^[[5~' up-history
# bindkey '^[[6~' down-history
bindkey '^[[5~' history-search-backward
bindkey '^[[6~' history-search-forward

# Terminal
# Unbind option up/down
bindkey '^[^[[A' no-op
bindkey '^[^[[B' no-op

# Unbind F12
bindkey '^[[24~' no-op

# ghostty
# Unbind option up/down
bindkey '^[[1;3A' no-op
bindkey '^[[1;3B' no-op

# VS Code integrated terminal
# Unbind option up/down
bindkey '^[[1;5A' no-op
bindkey '^[[1;5B' no-op

# Place cursor at the end of the line after searching through history
for direction (up down) {
    autoload $direction-line-or-beginning-search
    zle -N $direction-line-or-beginning-search
    key=$terminfo[kcu$direction[1]1]
    for key ($key ${key/O/[})
        bindkey $key $direction-line-or-beginning-search
}

#
# Plugins/extensions
#

# # python env
# if [[ -f $(brew --prefix)/bin/pyenv ]] ; then
#     eval "$(pyenv init --path)"
#     eval "$(pyenv init -)"
# fi

# if [[ -f $(command -v pyenv-virtualenv-init) ]] ; then
#     eval "$(pyenv virtualenv-init -)"
# fi

# direnv
if [[ -f $(command -v direnv) ]] ; then
    eval "$(direnv hook zsh)"
fi

# ruff completion
if [[ -f $(command -v direnv) ]] ; then
    eval "$(ruff generate-shell-completion zsh)"
fi

#
# Launch or use existing ssh-agent
#
check_ssh_agent
if [ $? -ne 0 ] ; then
    killall ssh-agent
    launch_ssh_agent
fi

#
# Prompt
#
eval "$(starship init zsh)"
