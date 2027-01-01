# PowerShell 7 profile
# Base: https://www.heyuan110.com/posts/ai/2026-09-17-modern-windows-shell-terminal-guide/

# --- PSReadLine: modo Vim ---
# Va primero: -EditMode reinicia los atajos, y PSFzf (mas abajo) debe registrarse despues.
# Esc = modo normal, i/a = insercion. El cursor indica el modo: bloque (normal), linea (insercion).
Set-PSReadLineOption -EditMode Vi -ViModeIndicator Script -ViModeChangeHandler {
    param($mode)
    $cursorShape = if ($mode -eq 'Command') { 1 } else { 5 }
    Write-Host -NoNewline "`e[$cursorShape q"
}

# --- PSReadLine: predicciones (historial + plugin) y autocompletado ---
Import-Module CompletionPredictor
Set-PSReadLineOption -PredictionSource HistoryAndPlugin
Set-PSReadLineOption -PredictionViewStyle ListView
Set-PSReadLineKeyHandler -Key Tab -Function Complete
# Colores de PSReadLine con la paleta Mako (misma que Windows Terminal / Oh My Posh).
# Cada tipo de token lleva un tono distinto para que el resaltado se note al escribir:
# comandos (cd, git...) en verde mako negrita, parametros cian, cadenas dorado, palabras clave rojo.
Set-PSReadLineOption -Colors @{
    Default                = "`e[38;2;232;236;234m"     # blanco neutro: comandos y tokens destacan sobre el texto normal
    Command                = "`e[1;38;2;61;255;143m"    # mako negrita
    Parameter              = "`e[38;2;61;245;216m"      # lifestream
    String                 = "`e[38;2;242;210;122m"     # gold
    Number                 = "`e[38;2;220;194;255m"     # materia claro
    Variable               = "`e[38;2;197;155;255m"     # materia
    Keyword                = "`e[1;38;2;255;163;170m"   # ifrit claro negrita (if, foreach...)
    Type                   = "`e[38;2;140;255;190m"     # glow
    Member                 = "`e[38;2;140;250;232m"     # lifestream claro
    Operator               = "`e[38;2;154;168;161m"     # gris atenuado (| ; = ..), como fish/zsh-syntax-highlighting
    Comment                = "`e[3;38;2;127;165;149m"   # moss cursiva
    Emphasis               = "`e[1;38;2;242;210;122m"   # coincidencias de busqueda
    Error                  = "`e[38;2;255;122;133m"     # ifrit
    InlinePrediction       = "`e[3;38;2;111;143;127m"   # brightBlack cursiva
    ListPrediction         = "`e[38;2;61;255;143m"
    ListPredictionSelected = "`e[48;2;19;74;48m"
    Selection              = "`e[48;2;19;74;48m"
}

# --- fzf: Ctrl+T elige archivos, Ctrl+R busca en el historial ---
$env:FZF_DEFAULT_OPTS = '--color=fg:#D4F7E2,bg:-1,hl:#3DFF8F,fg+:#EEFFF5,bg+:#134A30,hl+:#8CFFBE,' +
    'info:#7FA595,prompt:#3DFF8F,pointer:#3DFF8F,marker:#C59BFF,spinner:#3DF5D8,header:#7FA595,border:#3E5A4C ' +
    '--pointer=▶ --marker=◆ --border=rounded'
Import-Module PSFzf
Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r'

# --- Iconos en listados y autocompletado de git ---
Import-Module Terminal-Icons
# El tema Mako vive en el repo; en una maquina nueva se registra una vez (Terminal-Icons lo persiste)
if (-not (Get-TerminalIconsColorTheme).ContainsKey('mako')) {
    Add-TerminalIconsColorTheme -Path (Join-Path $HOME '.config\terminal-icons\mako.psd1')
}
Set-TerminalIconsTheme -ColorTheme mako
# Terminal-Icons 0.11 pinta las carpetas normales con el color base del terminal y su tema
# no permite cambiarlo; se fija aqui el verde brillo #8CFFBE (paleta Mako).
& (Get-Module Terminal-Icons) { $script:colorSequences['mako'].Types.Directories[''] = "`e[38;2;140;255;190m" }
Import-Module posh-git

# --- Prompt: va al final porque reemplaza la funcion prompt ---
$ompConfig = Join-Path $HOME '.config\oh-my-posh\mako.omp.json'
if (Test-Path $ompConfig) {
    oh-my-posh init pwsh --config $ompConfig | Invoke-Expression
} else {
    Write-Warning "Oh My Posh: no se encontro $ompConfig"
}

# --- Listados con eza (colores por tipo, iconos y estado git; tema en ~/.config/eza/theme.yml) ---
# ls/ll/la/lt devuelven texto: para objetos de PowerShell usa Get-ChildItem (gci, dir).
$env:EZA_CONFIG_DIR = Join-Path $HOME '.config\eza'
if (Get-Command eza -CommandType Application -ErrorAction SilentlyContinue) {
    Remove-Item Alias:ls -Force -ErrorAction SilentlyContinue   # los alias tienen prioridad sobre las funciones
    function ls { eza --icons=auto --group-directories-first @args }
    function ll { eza -l --icons=auto --group-directories-first --git --time-style=relative @args }
    function la { eza -la --icons=auto --group-directories-first --git @args }
    function lt { eza --tree --level=2 --icons=auto --group-directories-first @args }
} else {
    Set-Alias -Name ll -Value Get-ChildItem
}

# --- Alias ---
Set-Alias -Name g -Value git

# --- Navegacion ---
function .. { Set-Location .. }
function ... { Set-Location ..\.. }
function .... { Set-Location ..\..\.. }

function mkcd {
    param([Parameter(Mandatory)][string]$Path)
    Set-Location (New-Item -ItemType Directory -Path $Path -Force)
}

function gcd {
    $root = git rev-parse --show-toplevel 2>$null
    if ($root) { Set-Location $root } else { Write-Warning 'No estas dentro de un repositorio git' }
}

# --- Sistema ---
function sysinfo {
    $os = Get-CimInstance Win32_OperatingSystem
    $cpu = (Get-CimInstance Win32_Processor | Select-Object -First 1).Name
    $disk = Get-PSDrive C
    [pscustomobject]@{
        OS         = $os.Caption
        CPU        = $cpu
        'RAM (GB)' = '{0:N1} libre / {1:N1} total' -f ($os.FreePhysicalMemory / 1MB), ($os.TotalVisibleMemorySize / 1MB)
        'C: (GB)'  = '{0:N1} libre / {1:N1} usado' -f ($disk.Free / 1GB), ($disk.Used / 1GB)
        PowerShell = $PSVersionTable.PSVersion.ToString()
    }
}

function Get-PortProcess {
    param([Parameter(Mandatory)][int]$Port)
    $ids = Get-NetTCPConnection -LocalPort $Port -ErrorAction SilentlyContinue |
        Select-Object -ExpandProperty OwningProcess -Unique
    if (-not $ids) { Write-Warning "Puerto $Port no esta en uso"; return }
    Get-Process -Id $ids -ErrorAction SilentlyContinue | Select-Object Id, ProcessName, Path
}
Set-Alias -Name portof -Value Get-PortProcess

# --- RGB: OpenRGB (servicio) + paleta Mako. Uso: rgb list | rgb theme mako | rgb color 00FF66 | rgb off ---
function rgb { uv run -q --no-project --with openrgb-python python -I (Join-Path $HOME '.config\openrgb\rgb.py') @args }

# --- SSH ---
function mac { ssh mac @args }

# --- fastfetch (tema Mako en ~/.config/fastfetch/config.jsonc) ---
# Se muestra una vez al abrir una pestana de Windows Terminal, no en shells anidadas ni redirigidas.
if ($env:WT_SESSION -and -not $env:MAKO_FETCH_SHOWN -and -not [Console]::IsOutputRedirected -and
    (Get-Command fastfetch -CommandType Application -ErrorAction SilentlyContinue)) {
    $env:MAKO_FETCH_SHOWN = '1'
    fastfetch
}
