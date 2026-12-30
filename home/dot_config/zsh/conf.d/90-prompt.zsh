# Oh My Posh, same themes as PowerShell. OMP_THEME=mako (default) | icecrown | pure
# Live eval: the init carries a per-shell session id (OMP caches the heavy script itself).
eval "$(oh-my-posh init zsh --config "$XDG_CONFIG_HOME/oh-my-posh/${OMP_THEME:-mako}.omp.json")"
