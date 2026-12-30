# =============================================================================
# Prompt Configuration
# =============================================================================
# Oh My Posh (same theme as Windows PowerShell) when installed, else starship.
# Theme: OMP_THEME=mako|icecrown|pure (files in apps/oh-my-posh, linked to ~/.config/oh-my-posh)

local _omp_config="$HOME/.config/oh-my-posh/${OMP_THEME:-mako}.omp.json"
local _starship_cache="$ZSH_CACHE_DIR/starship.zsh"

if (( $+commands[oh-my-posh] )) && [[ -f "$_omp_config" ]]; then
    eval "$(oh-my-posh init zsh --config "$_omp_config")"
elif [[ -f "$_starship_cache" ]]; then
    source "$_starship_cache"
elif (( $+commands[starship] )); then
    # Generate cache for next time
    command starship init zsh > "$_starship_cache" 2>/dev/null
    source "$_starship_cache"
else
    # Minimal fallback prompt (instant)
    PS1='%F{cyan}%~%f %F{green}❯%f '
fi