#!/bin/sh
# macOS / WSL bootstrap: mise -> chezmoi -> clone to ~/dotfiles -> apply.
set -eu

export PATH="$HOME/.local/bin:$PATH"
command -v mise >/dev/null 2>&1 || curl -fsSL https://mise.run | MISE_QUIET=1 sh

# chezmoi comes from mise; ~/.config/mise/config.toml keeps it updated afterwards
exec mise exec chezmoi@latest -- chezmoi init --apply --source "$HOME/dotfiles" alevelazcode/dotfiles
