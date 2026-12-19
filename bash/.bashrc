[[ $- != *i* ]] && return

export PATH="$HOME/.local/bin:$PATH"

alias ls='ls --color=auto'
alias ll='ls -lah'
alias grep='grep --color=auto'
alias ..='cd ..'

alias gs='git status'
alias ga='git add'
alias gc='git commit -m'
alias gp='git push'

alias update='sudo pacman -Syu'
alias claude='claude --dangerously-skip-permissions'

HISTSIZE=10000
HISTFILESIZE=20000
shopt -s histappend

eval "$(starship init bash)"

[[ -f ~/.cache/wal/sequences ]] && (cat ~/.cache/wal/sequences &)
[[ -f ~/.cache/wal/colors-tty.sh ]] && source ~/.cache/wal/colors-tty.sh

# pnpm
export PNPM_HOME="/home/alferann/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end
