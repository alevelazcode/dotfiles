# Language runtime settings (versions come from mise, see ~/.config/mise/config.toml).

export NODE_OPTIONS='--max-old-space-size=4096'
export PNPM_HOME="$XDG_DATA_HOME/pnpm"   # `pnpm add -g` binaries
path=("$PNPM_HOME" $path)

export PYTHONDONTWRITEBYTECODE=1
export PIP_DISABLE_PIP_VERSION_CHECK=1

export DOTNET_CLI_TELEMETRY_OPTOUT=1
export DOTNET_NOLOGO=1
