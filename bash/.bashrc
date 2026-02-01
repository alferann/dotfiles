[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias ll='ls -lah'
alias grep='grep --color=auto'
alias ..='cd ..'

alias gs='git status'
alias ga='git add'
alias gc='git commit -m'
alias gp='git push'

alias update='sudo pacman -Syu'

HISTSIZE=10000
HISTFILESIZE=20000
shopt -s histappend

eval "$(starship init bash)"

(cat ~/.cache/wal/sequences &)
source ~/.cache/wal/colors-tty.sh
