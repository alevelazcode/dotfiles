# CLI tool integrations. Static init scripts are cached by `cached-init` (functions/).

# mise: toolchain + per-project versions (mise.toml, .nvmrc, .node-version, ...).
# Live eval (its output embeds the current PATH), deferred until after the first prompt;
# until then the shims from env.zsh resolve the same per-directory versions.
zsh-defer -c 'eval "$(mise activate zsh)"'

# zoxide: `z <dir>` / `zi`
cached-init zoxide init zsh && source "$REPLY"

# fzf: Ctrl-R history, Ctrl-T files, Alt-C dirs
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
export FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND
export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
export FZF_DEFAULT_OPTS='--height 40% --layout reverse --border rounded --info inline-right'
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:300 {}'"
export FZF_ALT_C_OPTS="--preview 'eza --tree --level 2 --color=always --icons=always {}'"
cached-init fzf --zsh && source "$REPLY"

# Theming shared with Neovim (Nordic) and PowerShell (eza theme)
export EZA_CONFIG_DIR="$XDG_CONFIG_HOME/eza"
export BAT_THEME='Nord'   # bat built-in; also delta's syntax theme
export MANPAGER='nvim +Man!'
