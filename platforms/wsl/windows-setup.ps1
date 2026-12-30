# =============================================================================
# Windows-side Android setup for WSL2 (emulator runs on Windows, builds run in WSL)
# =============================================================================
# No Android Studio needed and no Admin needed:
#   - Eclipse Temurin JDK 17 (portable zip) -> %LOCALAPPDATA%\Programs\Temurin\jdk-17
#   - Latest Android cmdline-tools, platform-tools, emulator, a Play Store system image
#   - An AVD (Pixel 9, Android 36.1) and user env vars (JAVA_HOME, ANDROID_HOME, PATH)
# Optional, only when run elevated: Hyper-V firewall "Allow" for WSL (Expo Go on a physical phone).
#
# From WSL:
#   powershell.exe -ExecutionPolicy Bypass -File "$(wslpath -w ~/dotfiles/platforms/wsl/windows-setup.ps1)"
# Then in WSL: android-emu  (adb/emulator wrappers come from shell/zsh/modular/dev/android.zsh)
# =============================================================================

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

function Write-Status { param($m) Write-Host "[INFO] $m" -ForegroundColor Blue }
function Write-Ok     { param($m) Write-Host "[OK]   $m" -ForegroundColor Green }
function Write-Warn   { param($m) Write-Host "[WARN] $m" -ForegroundColor Yellow }

$sdk       = "$env:LOCALAPPDATA\Android\Sdk"
$jdk       = "$env:LOCALAPPDATA\Programs\Temurin\jdk-17"
$avdName   = 'Pixel_9_API_36'
$sysImage  = 'system-images;android-36.1;google_apis_playstore;x86_64'
$work      = Join-Path $env:TEMP ("android-setup-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory $work | Out-Null

try {
    # 1. JDK 17 (portable) ---------------------------------------------------
    if (-not (Test-Path "$jdk\bin\java.exe")) {
        Write-Status 'Downloading Eclipse Temurin JDK 17...'
        Invoke-WebRequest 'https://api.adoptium.net/v3/binary/latest/17/ga/windows/x64/jdk/hotspot/normal/eclipse' -OutFile "$work\jdk.zip"
        Expand-Archive "$work\jdk.zip" "$work\jdk"
        New-Item -ItemType Directory (Split-Path $jdk) -Force | Out-Null
        Move-Item (Get-ChildItem "$work\jdk" -Directory | Select-Object -First 1).FullName $jdk
    }
    $env:JAVA_HOME = $jdk
    Write-Ok "JDK: $((Select-String -Path "$jdk\release" -Pattern '^JAVA_VERSION=').Line)"

    # 2. cmdline-tools (latest) ---------------------------------------------
    if (-not (Test-Path "$sdk\cmdline-tools\latest\bin\sdkmanager.bat")) {
        $xml = (Invoke-WebRequest 'https://dl.google.com/android/repository/repository2-3.xml' -UseBasicParsing).Content
        $zip = ([regex]::Matches($xml, 'commandlinetools-win-(\d+)_latest\.zip') |
            Sort-Object { [int]$_.Groups[1].Value } | Select-Object -Last 1).Value
        Write-Status "Downloading $zip..."
        Invoke-WebRequest "https://dl.google.com/android/repository/$zip" -OutFile "$work\ct.zip"
        Expand-Archive "$work\ct.zip" "$work\ct"
        New-Item -ItemType Directory "$sdk\cmdline-tools" -Force | Out-Null
        Move-Item "$work\ct\cmdline-tools" "$sdk\cmdline-tools\latest"
    }
    $sm  = "$sdk\cmdline-tools\latest\bin\sdkmanager.bat"
    $avd = "$sdk\cmdline-tools\latest\bin\avdmanager.bat"
    Write-Ok 'Android cmdline-tools ready'

    # 3. SDK packages -----------------------------------------------------------
    $ErrorActionPreference = 'Continue'
    ("y`n" * 30) | & $sm "--sdk_root=$sdk" --licenses *> $null
    Write-Status 'Installing/updating platform-tools, emulator and system image...'
    & $sm "--sdk_root=$sdk" --install 'platform-tools' 'emulator' $sysImage *> $null
    Write-Ok 'SDK packages up to date'

    # 4. AVD --------------------------------------------------------------------
    $emu = "$sdk\emulator\emulator.exe"
    if (-not ((& $emu -list-avds) -contains $avdName)) {
        'no' | & $avd create avd -n $avdName -k $sysImage -d 'pixel_9' *> $null
    }
    Write-Ok "AVDs: $((& $emu -list-avds) -join ', ')"
    Write-Status ((& $emu -accel-check 2>&1) -join ' ')

    # 5. User environment ----------------------------------------------------
    [Environment]::SetEnvironmentVariable('JAVA_HOME', $jdk, 'User')
    foreach ($v in 'ANDROID_HOME', 'ANDROID_SDK_ROOT') { [Environment]::SetEnvironmentVariable($v, $sdk, 'User') }
    $p = [Environment]::GetEnvironmentVariable('Path', 'User')
    foreach ($e in "$sdk\platform-tools", "$sdk\emulator", "$sdk\cmdline-tools\latest\bin") {
        if ($p -notlike "*$e*") { $p = "$e;$p" }
    }
    [Environment]::SetEnvironmentVariable('Path', $p, 'User')
    Write-Ok 'JAVA_HOME, ANDROID_HOME and PATH set for the user'

    # 6. Optional (Admin): Hyper-V firewall for WSL -------------------------
    $isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
        [Security.Principal.WindowsBuiltInRole]::Administrator)
    if ($isAdmin) {
        $vm = '{40E0AC32-46A5-438A-A0B2-2B479E8F2E90}'
        Set-NetFirewallHyperVVMSetting -Name $vm -DefaultInboundAction Allow
        Write-Ok 'Hyper-V firewall: WSL inbound allowed (Expo Go on physical devices)'
    } else {
        Write-Status 'Not elevated: skipped Hyper-V firewall (only needed for Expo Go on a physical phone)'
    }
} finally {
    Remove-Item $work -Recurse -Force -ErrorAction SilentlyContinue
}
