# =============================================================================
# Windows-native config <-> dotfiles
# =============================================================================
# Windows apps can't follow WSL symlinks, so these files are copied.
#   Export (Windows -> repo):  pwsh -File sync.ps1 -Export
#   Apply  (repo -> Windows):  pwsh -File sync.ps1 -Apply     (backs up first)
# Run from Windows, e.g.:
#   pwsh -File \\wsl.localhost\Ubuntu\home\aleja\dotfiles\platforms\windows\sync.ps1 -Apply
# Secrets: yasb weather api_key lives in the user env var YASB_WEATHER_API_KEY,
# the repo only keeps the placeholder __YASB_WEATHER_API_KEY__.
# =============================================================================
[CmdletBinding(DefaultParameterSetName = 'Apply')]
param(
    [Parameter(ParameterSetName = 'Export', Mandatory)][switch]$Export,
    [Parameter(ParameterSetName = 'Apply')][switch]$Apply
)
$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$cfg  = Join-Path $HOME '.config'
$wt   = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json'
$psProfile = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'PowerShell\Microsoft.PowerShell_profile.ps1'

# repo-relative path => Windows path
$map = [ordered]@{
    'apps\oh-my-posh\mako.omp.json'                          = "$cfg\oh-my-posh\mako.omp.json"
    'apps\oh-my-posh\icecrown.omp.json'                      = "$cfg\oh-my-posh\icecrown.omp.json"
    'apps\oh-my-posh\pure.omp.json'                          = "$cfg\oh-my-posh\pure.omp.json"
    'apps\eza\theme.yml'                                     = "$cfg\eza\theme.yml"
    'apps\fastfetch\mako\config.jsonc'                       = "$cfg\fastfetch\config.jsonc"
    'apps\fastfetch\mako\materia.ans'                        = "$cfg\fastfetch\materia.ans"
    'apps\fastfetch\mako\mklogo.py'                          = "$cfg\fastfetch\mklogo.py"
    'platforms\windows\windows-terminal\settings.json'       = $wt
    'platforms\windows\powershell\Microsoft.PowerShell_profile.ps1' = $psProfile
    'platforms\windows\terminal-icons\mako.psd1'             = "$cfg\terminal-icons\mako.psd1"
    'platforms\windows\terminal-icons\icecrown.psd1'         = "$cfg\terminal-icons\icecrown.psd1"
    'platforms\windows\yasb\config.yaml'                     = "$cfg\yasb\config.yaml"
    'platforms\windows\yasb\styles.css'                      = "$cfg\yasb\styles.css"
    'platforms\windows\openrgb\rgb.py'                       = "$cfg\openrgb\rgb.py"
}
$placeholder = '__YASB_WEATHER_API_KEY__'

if ($Export) {
    foreach ($rel in $map.Keys) {
        $src = $map[$rel]; $dst = Join-Path $repo $rel
        if (-not (Test-Path $src)) { Write-Warning "missing: $src"; continue }
        New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null
        Copy-Item $src $dst -Force
        if ($rel -like '*yasb\config.yaml') {
            (Get-Content $dst -Raw) -replace 'api_key:\s*"[^"_][^"]*"', "api_key: `"$placeholder`"" | Set-Content $dst -NoNewline -Encoding utf8
        }
        "exported  $rel"
    }
    return
}

$stamp  = Get-Date -Format 'yyyyMMdd-HHmmss'
$backup = Join-Path $cfg "dotfiles-backup\$stamp"
foreach ($rel in $map.Keys) {
    $src = Join-Path $repo $rel; $dst = $map[$rel]
    if (Test-Path $dst) {
        $b = Join-Path $backup ($rel -replace '[\\/]', '_')
        New-Item -ItemType Directory -Force $backup | Out-Null
        Copy-Item $dst $b -Force
    }
    New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null
    Copy-Item $src $dst -Force
    if ($rel -like '*yasb\config.yaml') {
        if ($env:YASB_WEATHER_API_KEY) {
            (Get-Content $dst -Raw).Replace($placeholder, $env:YASB_WEATHER_API_KEY) | Set-Content $dst -NoNewline -Encoding utf8
        } else { Write-Warning 'YASB_WEATHER_API_KEY not set: weather widget will not work' }
    }
    "applied   $rel"
}
"backup of previous files: $backup"
