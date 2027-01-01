# Aliases (same ls family as the PowerShell profile).

alias ls='eza --icons=auto --group-directories-first'
alias ll='eza -l --icons=auto --group-directories-first --git --time-style=relative'
alias la='ll -a'
alias lt='eza --tree --level=2 --icons=auto --group-directories-first'
alias cat='bat --paging=never --style=plain'

alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

alias v=nvim vi=nvim vim=nvim
alias c=clear

# Git
alias g=git
alias ga='git add'
alias gs='git status -s'
alias gd='git diff'
alias gb='git branch'
alias gco='git checkout'
alias gsw='git switch'
alias gp='git push'
alias gpl='git pull'
alias gl='git lg'   # format defined once, in git/config
alias lg=lazygit

# Docker
alias d=docker
alias dc='docker compose'
alias dcu='docker compose up -d'
alias dcd='docker compose down'
alias dcdv='docker compose down -v'
alias dcr='docker compose restart'
alias dcl='docker compose logs -f'
alias dps='docker ps'
alias lzd=lazydocker

# Node
alias pn=pnpm
alias pni='pnpm install'
alias pnd='pnpm dev'
alias pnb='pnpm build'
alias nrd='npm run dev'
alias nrb='npm run build'
