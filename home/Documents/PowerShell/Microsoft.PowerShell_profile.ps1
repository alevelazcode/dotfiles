# PowerShell 7 profile
# Base: https://www.heyuan110.com/posts/ai/2026-09-17-modern-windows-shell-terminal-guide/

using namespace Microsoft.PowerShell

# PSReadLine y PSFzf solo en una consola interactiva: con la salida redirigida (pwsh -Command ... | x)
# fallan -PredictionSource y -PredictionViewStyle.
$interactive = $Host.Name -eq 'ConsoleHost' -and -not [Console]::IsOutputRedirected

# --- PSReadLine: modo Vim ---
# Va primero: -EditMode reinicia los atajos, y PSFzf (mas abajo) debe registrarse despues.
# Esc = modo normal, i/a = insercion. El cursor indica el modo: bloque (normal), linea (insercion).
if ($interactive) {
    Set-PSReadLineOption -EditMode Vi -ViModeIndicator Script -ViModeChangeHandler {
        param($mode)
        $cursorShape = if ($mode -eq 'Command') { 1 } else { 5 }
        Write-Host -NoNewline "`e[$cursorShape q"
    }

    # --- PSReadLine: predicciones (historial + plugin) y autocompletado ---
    Import-Module CompletionPredictor
    Set-PSReadLineOption -PredictionSource HistoryAndPlugin
    # InlineView: sugerencia en gris sobre la misma linea, como zsh-autosuggestions (F2 alterna con la lista).
    # En insercion, flecha derecha la acepta entera y Ctrl+flecha derecha palabra a palabra.
    Set-PSReadLineOption -PredictionViewStyle InlineView
    Set-PSReadLineKeyHandler -Key Tab -Function Complete
    Set-PSReadLineKeyHandler -Key Ctrl+RightArrow -ViMode Insert -Function ForwardWord

    # En modo normal, al final de la linea: l, L, $ y flecha derecha aceptan la sugerencia entera; w y e, una
    # palabra. En medio de la linea conservan su movimiento de Vim.
    # PSReadLine apaga las predicciones en modo normal: se vuelve a insercion y se inserta y borra un
    # espacio para forzar que la recalcule.
    Set-PSReadLineKeyHandler -Key l, L, RightArrow, '$', w, e -ViMode Command -BriefDescription AcceptSuggestionOrMove -ScriptBlock {
        param($key, $arg)
        $line = $null
        $cursor = 0
        [PSConsoleReadLine]::GetBufferState([ref]$line, [ref]$cursor)
        if ($line -and $cursor -ge $line.Length - 1) {
            [PSConsoleReadLine]::ViInsertWithAppend()
            [PSConsoleReadLine]::Insert(' ')
            [PSConsoleReadLine]::BackwardDeleteChar()
            if ($key.KeyChar -in 'w', 'e') {
                [PSConsoleReadLine]::AcceptNextSuggestionWord()
            } else {
                [PSConsoleReadLine]::AcceptSuggestion()
            }
            [PSConsoleReadLine]::ViCommandMode()
            return
        }
        switch ($key.KeyChar) {
            '$' { [PSConsoleReadLine]::MoveToEndOfLine($key, $arg) }
            'w' { [PSConsoleReadLine]::ViNextWord($key, $arg) }
            'e' { [PSConsoleReadLine]::NextWordEnd($key, $arg) }
            default { [PSConsoleReadLine]::ViForwardChar($key, $arg) }
        }
    }

    # Edicion de linea estilo Emacs en insercion: mismos atajos que zsh (conf.d/20-keybindings.zsh).
    # Ctrl+W no esta: Windows Terminal lo usa para cerrar la pestana.
    @{
        'Ctrl+a'        = 'BeginningOfLine'
        'Ctrl+e'        = 'EndOfLine'
        'Ctrl+k'        = 'KillLine'
        'Ctrl+u'        = 'BackwardKillInput'
        'Ctrl+y'        = 'Yank'
        'UpArrow'       = 'HistorySearchBackward'   # busca por el prefijo escrito
        'DownArrow'     = 'HistorySearchForward'
        'Alt+b'         = 'BackwardWord'
        'Alt+f'         = 'ForwardWord'
        'Ctrl+x,Ctrl+e' = 'ViEditVisually'          # edita la linea en $env:VISUAL
    }.GetEnumerator() | ForEach-Object { Set-PSReadLineKeyHandler -Key $_.Key -ViMode Insert -Function $_.Value }
    Set-PSReadLineKeyHandler -Key 'Ctrl+x,Ctrl+c' -ViMode Insert -BriefDescription CopyCommandLine -ScriptBlock {
        $line = $null
        $cursor = 0
        [PSConsoleReadLine]::GetBufferState([ref]$line, [ref]$cursor)
        if ($line) { Set-Clipboard -Value $line }
    }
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

    # --- fzf: Alt+T elige archivos, Ctrl+R busca en el historial (Ctrl+T abre pestana en Windows Terminal) ---
    $env:FZF_DEFAULT_OPTS = '--color=fg:#D4F7E2,bg:-1,hl:#3DFF8F,fg+:#EEFFF5,bg+:#134A30,hl+:#8CFFBE,' +
        'info:#7FA595,prompt:#3DFF8F,pointer:#3DFF8F,marker:#C59BFF,spinner:#3DF5D8,header:#7FA595,border:#3E5A4C ' +
        '--pointer=▶ --marker=◆ --border=rounded'
    Import-Module PSFzf
    Set-PsFzfOption -PSReadlineChordProvider 'Alt+t' -PSReadlineChordReverseHistory 'Ctrl+r'
}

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

# --- Editor ---
$env:EDITOR = $env:VISUAL = 'nvim'

# --- Alias: los mismos que en zsh (conf.d/50-aliases.zsh y functions/) ---
# Un alias de PowerShell no admite argumentos: los que llevan subcomando son funciones.
'v', 'vi', 'vim' | ForEach-Object { Set-Alias -Name $_ -Value nvim }
Set-Alias -Name c -Value Clear-Host
Set-Alias -Name g -Value git
Set-Alias -Name lg -Value lazygit
Set-Alias -Name d -Value docker
Set-Alias -Name lzd -Value lazydocker
Set-Alias -Name pn -Value pnpm

# Git
function ga { git add @args }
function gs { git status -s @args }
function gd { git diff @args }
function gb { git branch @args }
function gco { git checkout @args }
function gsw { git switch @args }
function gpl { git pull @args }
function gcp {
    param([Parameter(Mandatory)][string]$Branch)
    git switch $Branch && git pull
}

# Docker
function dc { docker compose @args }
function dcu { docker compose up -d @args }
function dcd { docker compose down @args }
function dcdv { docker compose down -v @args }
function dcr { docker compose restart @args }
function dcl { docker compose logs -f @args }
function dps { docker ps @args }
function docker-clean { docker system prune -f && docker volume prune -f }

# Node
function pni { pnpm install @args }
function pnd { pnpm dev @args }
function pnb { pnpm build @args }
function nrd { npm run dev @args }
function nrb { npm run build @args }

# Estos nombres ya son alias de PowerShell (Get-Content, Get-Location, Get-ItemProperty). Solo se
# sustituyen en una consola interactiva, para no cambiar lo que hace un script.
if ($interactive) {
    Remove-Item Alias:gc, Alias:gl, Alias:gp -Force -ErrorAction SilentlyContinue
    function gc { git commit -m "$args" }
    function gl { git lg @args }   # formato definido una vez, en git/config
    function gp { git push @args }
    if (Get-Command bat -CommandType Application -ErrorAction Ignore) {
        Remove-Item Alias:cat -Force -ErrorAction SilentlyContinue
        function cat { $input | bat --paging=never --style=plain @args }
    }
}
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

function killport {
    param([Parameter(Mandatory)][int]$Port)
    # Solo quien escucha, no los clientes conectados al puerto.
    $ids = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue |
        Select-Object -ExpandProperty OwningProcess -Unique
    if (-not $ids) { "Nada escucha en el puerto $Port"; return }
    Stop-Process -Id $ids -Force -PassThru | ForEach-Object { "Terminado $($_.ProcessName) ($($_.Id)) en el puerto $Port" }
}

function myip { Invoke-RestMethod https://ipinfo.io/ip }
# --- RGB: OpenRGB (servicio) + paleta Mako. Uso: rgb list | rgb theme mako | rgb color 00FF66 | rgb off ---
function rgb { uv run -q --no-project --with openrgb-python python -I (Join-Path $HOME '.config\openrgb\rgb.py') @args }

# --- SSH ---
function mac { ssh mac @args }

# --- fastfetch (tema Mako en ~/.config/fastfetch/config.jsonc) ---
# Se muestra una vez al abrir una pestana de Windows Terminal, no en shells anidadas ni redirigidas.
if ($env:WT_SESSION -and -not $env:FASTFETCH_SHOWN -and $interactive -and
    (Get-Command fastfetch -CommandType Application -ErrorAction SilentlyContinue)) {
    $env:FASTFETCH_SHOWN = '1'
    fastfetch
}
