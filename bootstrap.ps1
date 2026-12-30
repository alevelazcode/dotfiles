# Windows bootstrap: PowerShell 7 + chezmoi (winget) -> clone to ~/dotfiles -> apply.
# The rest of the packages come from .chezmoidata/packages.yaml on apply.
$ErrorActionPreference = 'Stop'

foreach ($id in 'Microsoft.PowerShell', 'Git.Git', 'twpayne.chezmoi') {
    winget install --id $id --exact --source winget --silent --disable-interactivity `
        --accept-package-agreements --accept-source-agreements | Out-Null
}
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')

chezmoi init --apply --source "$HOME\dotfiles" alevelazcode/dotfiles
