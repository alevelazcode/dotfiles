# Key bindings on top of vi mode. Tab belongs to fzf-tab, Ctrl-R/Ctrl-T/Alt-C to fzf.

# Emacs-style line editing
bindkey '^A' beginning-of-line
bindkey '^E' end-of-line
bindkey '^K' kill-line
bindkey '^U' backward-kill-line
bindkey '^W' backward-kill-word
bindkey '^Y' yank
bindkey '^L' clear-screen

# Up/Down: history search by the typed prefix
bindkey '^[[A' history-beginning-search-backward
bindkey '^[OA' history-beginning-search-backward
bindkey '^[[B' history-beginning-search-forward
bindkey '^[OB' history-beginning-search-forward

# Word navigation (Alt/Ctrl + arrows)
bindkey '^[b' backward-word
bindkey '^[f' forward-word
bindkey '^[[1;3D' backward-word
bindkey '^[[1;3C' forward-word
bindkey '^[[1;5D' backward-word
bindkey '^[[1;5C' forward-word

# Home / End / Delete
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[[1~' beginning-of-line
bindkey '^[[4~' end-of-line
bindkey '^[[3~' delete-char

# Ctrl-X Ctrl-E: edit the command line in $EDITOR
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line

# Ctrl-X Ctrl-C: copy the command line to the clipboard
copy-command() { copy "$BUFFER" && zle -M "Command copied to clipboard" }
zle -N copy-command
bindkey '^X^C' copy-command
