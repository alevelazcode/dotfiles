# Install Node.js global packages (Node.js managed via FNM)
echo "Installing Node.js global packages..."

if ! command -v fnm &> /dev/null; then
    echo "FNM not found. Install it first via your platform setup script."
    return 0
fi

# Ensure FNM environment is loaded (--shell bash avoids zsh-only hooks
# like autoload/add-zsh-hook that fail when sourced from install.sh)
eval "$(fnm env --shell bash)"

# pnpm: skip if a standalone pnpm is already installed (WSL setup does that)
command -v pnpm &> /dev/null || npm install -g pnpm
# yarn: corepack where bundled (Node < 25), else global npm package
if command -v corepack &> /dev/null; then corepack enable; else command -v yarn &> /dev/null || npm install -g yarn; fi

echo "Node.js packages installation complete"
