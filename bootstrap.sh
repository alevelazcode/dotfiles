#!/bin/sh
# macOS / WSL bootstrap: mise -> chezmoi -> clone to ~/dotfiles -> apply.
set -eu

export PATH="$HOME/.local/bin:$PATH"
command -v mise >/dev/null 2>&1 || curl -fsSL https://mise.run | MISE_QUIET=1 sh

# chezmoi runs once through mise here; afterwards the CLI list (.chezmoidata/clis.yaml)
# installs it: Homebrew on macOS, mise on Linux.
exec mise exec chezmoi@latest -- chezmoi init --apply --source "$HOME/dotfiles" alevelazcode/dotfiles
