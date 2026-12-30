# =============================================================================
# WSL Specific Configuration
# =============================================================================

export DONT_PROMPT_WSL_INSTALL=1

# Fastfetch (Mako theme) once per Windows Terminal tab, like the PowerShell profile
if [[ -o interactive && -n "$WT_SESSION" && -z "$FASTFETCH_SHOWN" ]] && (( $+commands[fastfetch] )); then
    export FASTFETCH_SHOWN=1
    fastfetch
fi

# -----------------------------------------------------------------------------
# Aliases
# -----------------------------------------------------------------------------
alias explorer="explorer.exe"
alias clip="clip.exe"
alias notepad="notepad.exe"

if (( $+commands[wslview] )); then
    export BROWSER="wslview"
    alias open="wslview"
else
    alias open='cmd.exe /c start ""'
fi

[[ -L ~/winhome || -d ~/winhome ]] && alias winhome="cd ~/winhome"

# -----------------------------------------------------------------------------
# Functions
# -----------------------------------------------------------------------------

# Paste from Windows clipboard
paste() {
    powershell.exe -NoProfile -Command Get-Clipboard 2>/dev/null | tr -d '\r'
}

# Open Windows Explorer in current directory
explore() {
    explorer.exe "$(wslpath -w "${1:-.}")"
}
