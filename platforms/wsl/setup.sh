#!/bin/bash

# =============================================================================
# WSL2 Ubuntu Setup Script
# =============================================================================
# Always installs the latest release of each tool (re-run to update).
# Optional: WITH_ANDROID=1 ./install.sh wsl   -> Java 17 + Android SDK
# Optional: NODE_EXTRA_VERSIONS="22 24"       -> extra Node majors besides LTS
# =============================================================================

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_status()  { echo -e "${BLUE}[INFO]${NC} $1"; }
print_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
print_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }
print_error()   { echo -e "${RED}[ERROR]${NC} $1"; }

LOCAL_BIN="$HOME/.local/bin"
mkdir -p "$LOCAL_BIN"
export PATH="$LOCAL_BIN:$HOME/.cargo/bin:$PATH"

# Latest GitHub release tag (e.g. v1.2.3)
gh_latest() { curl -fsSL "https://api.github.com/repos/$1/releases/latest" | jq -r .tag_name; }

# Check WSL
check_wsl() {
    if [[ ! -f /proc/version ]] || ! grep -qi microsoft /proc/version; then
        print_error "This script is designed for WSL2. Use the Linux setup instead."
        exit 1
    fi
    print_success "WSL2 environment detected"
}

# Update system
update_system() {
    print_status "Updating system packages..."
    sudo apt update && sudo apt upgrade -y
    print_success "System updated"
}

# Install essential packages
install_essential_packages() {
    print_status "Installing essential packages..."

    # CLI-only — no X11/GUI packages (use Windows-side apps instead)
    sudo apt install -y \
        git \
        git-lfs \
        curl \
        wget \
        zsh \
        build-essential \
        cmake \
        pkg-config \
        libssl-dev \
        libreadline-dev \
        zlib1g-dev \
        libbz2-dev \
        libsqlite3-dev \
        libncursesw5-dev \
        xz-utils \
        libffi-dev \
        liblzma-dev \
        unzip \
        zstd \
        htop \
        fzf \
        tmux \
        jq \
        python3 \
        python3-venv \
        php-cli \
        php-xml \
        php-mbstring \
        openssh-client \
        avahi-daemon \
        libnss-mdns

    # WSL utilities (wslview, wslpath helpers, etc.)
    sudo apt install -y wslu 2>/dev/null || print_warning "wslu not available — install manually if needed"

    # mDNS so *.local hosts (e.g. the Mac) resolve inside WSL with mirrored networking
    sudo systemctl enable --now avahi-daemon 2>/dev/null || true
    git lfs install >/dev/null 2>&1 || true
}

# Install Neovim (latest stable release from GitHub)
install_neovim() {
    print_status "Installing Neovim (latest stable)..."
    local tag current=""
    tag=$(gh_latest neovim/neovim)
    command -v nvim &>/dev/null && current="v$(nvim --version | head -1 | awk '{print $2}' | sed 's/^v//')"
    if [[ "$current" == "$tag" ]]; then
        print_success "Neovim $tag already installed"
        return 0
    fi
    if dpkg -s neovim &>/dev/null; then sudo apt remove -y neovim neovim-runtime >/dev/null 2>&1 || true; fi
    curl -fsSL "https://github.com/neovim/neovim/releases/download/$tag/nvim-linux-x86_64.tar.gz" | sudo tar -xz -C /opt
    sudo rm -rf /opt/nvim && sudo mv /opt/nvim-linux-x86_64 /opt/nvim
    ln -sf /opt/nvim/bin/nvim "$LOCAL_BIN/nvim"
    print_success "Neovim $tag installed"
}

# Install Zinit
install_zinit() {
    print_status "Installing Zinit..."
    if [[ ! -d "${XDG_DATA_HOME:-$HOME/.local/share}/zinit/zinit.git" ]]; then
        NO_INPUT=1 NO_EDIT=1 NO_ANNEXES=1 bash -c "$(curl --fail --show-error --silent --location https://raw.githubusercontent.com/zdharma-continuum/zinit/HEAD/scripts/install.sh)"
        print_success "Zinit installed"
    else
        print_success "Zinit is already installed"
    fi
}

# Install Oh My Posh (prompt shared with Windows PowerShell; themes in apps/oh-my-posh)
install_oh_my_posh() {
    print_status "Installing/updating Oh My Posh..."
    curl -fsSL https://ohmyposh.dev/install.sh | bash -s -- -d "$LOCAL_BIN" >/dev/null
    print_success "Oh My Posh $(oh-my-posh version) installed"
}

# Install Fastfetch (latest release .deb; apt is usually behind)
install_fastfetch() {
    print_status "Installing Fastfetch (latest)..."
    local tag; tag=$(gh_latest fastfetch-cli/fastfetch)
    if command -v fastfetch &>/dev/null && [[ "$(fastfetch --version | awk '{print $2}')" == "$tag" ]]; then
        print_success "Fastfetch $tag already installed"
        return 0
    fi
    wget -qO /tmp/fastfetch.deb "https://github.com/fastfetch-cli/fastfetch/releases/download/$tag/fastfetch-linux-amd64.deb"
    sudo apt install -y /tmp/fastfetch.deb >/dev/null
    rm -f /tmp/fastfetch.deb
    print_success "Fastfetch $tag installed"
}

# Install Rust
install_rust() {
    print_status "Installing Rust..."
    if ! command -v rustup &> /dev/null; then
        curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
        print_success "Rust installed"
    else
        rustup update stable >/dev/null 2>&1 || true
        print_success "Rust updated"
    fi
    source "$HOME/.cargo/env"
}

# Install FNM (into ~/.local/bin so core/path.zsh finds it) + Node.js
install_fnm() {
    print_status "Installing/updating FNM..."
    curl -fsSL https://fnm.vercel.app/install | bash -s -- --install-dir "$LOCAL_BIN" --skip-shell >/dev/null
    eval "$(fnm env --shell bash)"
    print_success "$(fnm --version) installed"

    fnm install --lts
    fnm default lts-latest
    for v in ${NODE_EXTRA_VERSIONS:-}; do fnm install "$v"; done
    # corepack (yarn) where the Node version still bundles it (Node < 25)
    for v in $(fnm list | grep -oE 'v[0-9]+\.[0-9]+\.[0-9]+' | sort -u); do
        fnm exec --using="$v" corepack enable 2>/dev/null || true
    done
    print_success "Node.js: $(fnm list | grep -oE 'v[0-9.]+' | sort -uV | tr '\n' ' ')(default: lts-latest)"
}

# pnpm standalone (independent of the active Node version)
install_pnpm() {
    print_status "Installing/updating pnpm (standalone)..."
    local tag dir="$HOME/.local/share/pnpm"
    tag=$(gh_latest pnpm/pnpm)
    mkdir -p "$dir"
    rm -rf "$dir/dist"
    curl -fsSL "https://github.com/pnpm/pnpm/releases/download/$tag/pnpm-linux-x64.tar.gz" | tar -xz -C "$dir"
    chmod +x "$dir/pnpm"
    print_success "pnpm $tag installed in $dir"
}

# Go (latest; Mason builds gopls/delve/goimports-reviser/golines with it)
install_go() {
    print_status "Installing/updating Go..."
    local ver current=""
    ver=$(curl -fsSL 'https://go.dev/VERSION?m=text' | head -1)
    command -v go &>/dev/null && current=$(go env GOVERSION)
    if [[ "$current" == "$ver" ]]; then
        print_success "$ver already installed"
        return 0
    fi
    curl -fsSL "https://go.dev/dl/$ver.linux-amd64.tar.gz" | sudo tar -xz -C /tmp
    sudo rm -rf /usr/local/go && sudo mv /tmp/go /usr/local/go
    export PATH="/usr/local/go/bin:$PATH"
    print_success "$(go version)"
}

# win32yank: Neovim clipboard <-> Windows clipboard (installed on the Windows side)
install_win32yank() {
    print_status "Installing win32yank (Windows side)..."
    if command -v win32yank.exe &>/dev/null; then
        print_success "win32yank already available"
        return 0
    fi
    winget.exe install --id equalsraf.win32yank -e --silent --accept-package-agreements --accept-source-agreements >/dev/null 2>&1 \
        || print_warning "winget install equalsraf.win32yank failed — install it manually"
    # Link into ~/.local/bin: WSL only sees Windows PATH changes after `wsl --shutdown`
    local win_user exe
    win_user=$(cmd.exe /c "echo %USERNAME%" 2>/dev/null | tr -d '\r')
    exe=$(ls "/mnt/c/Users/$win_user/AppData/Local/Microsoft/WinGet/Packages/"equalsraf.win32yank_*/win32yank.exe 2>/dev/null | head -1)
    [[ -n "$exe" ]] && ln -sf "$exe" "$LOCAL_BIN/win32yank.exe" && print_success "win32yank linked in $LOCAL_BIN"
}

# uv (Python versions, venvs and CLI tools)
install_uv() {
    print_status "Installing/updating uv..."
    if command -v uv &>/dev/null; then uv self update >/dev/null 2>&1 || true
    else curl -LsSf https://astral.sh/uv/install.sh | env UV_NO_MODIFY_PATH=1 sh >/dev/null; fi
    uv python install >/dev/null 2>&1 || true
    print_success "$(uv --version)"
}

# AI coding CLIs (standalone binaries, not tied to a Node version)
install_ai_clis() {
    print_status "Installing/updating Claude Code..."
    if command -v claude &>/dev/null; then claude update >/dev/null 2>&1 || true
    else curl -fsSL https://claude.ai/install.sh | bash >/dev/null; fi
    print_success "Claude Code $(claude --version 2>/dev/null | awk '{print $1}')"

    print_status "Installing/updating Codex CLI..."
    local tag asset="codex-x86_64-unknown-linux-musl"
    tag=$(gh_latest openai/codex)
    curl -fsSL "https://github.com/openai/codex/releases/download/$tag/$asset.tar.gz" | tar -xz -C /tmp
    install -m 755 "/tmp/$asset" "$LOCAL_BIN/codex" && rm -f "/tmp/$asset"
    print_success "$(codex --version)"
}

# Install Java 17 JDK (required by React Native / Expo / Android)
install_java() {
    print_status "Installing Java 17 JDK..."
    if ! command -v javac &> /dev/null || ! java -version 2>&1 | grep -q "17"; then
        sudo apt install -y openjdk-17-jdk-headless
        sudo update-alternatives --set java  /usr/lib/jvm/java-17-openjdk-amd64/bin/java  2>/dev/null || true
        sudo update-alternatives --set javac /usr/lib/jvm/java-17-openjdk-amd64/bin/javac 2>/dev/null || true
        print_success "Java 17 JDK installed"
    else
        print_success "Java 17 JDK is already installed"
    fi
}

# Setup shell
setup_shell() {
    print_status "Setting up shell configuration..."
    if [[ "$(getent passwd "$USER" | cut -d: -f7)" != "$(command -v zsh)" ]]; then
        sudo chsh -s "$(command -v zsh)" "$USER"
    fi
    print_success "ZSH is the default shell"
}

# WSL-specific config
setup_wsl_config() {
    print_status "Setting up WSL-specific configurations..."

    # Try to create .wslconfig on the Windows side
    local win_user
    win_user=$(cmd.exe /c "echo %USERNAME%" 2>/dev/null | tr -d '\r' || echo "")
    local wslconfig="/mnt/c/Users/${win_user}/.wslconfig"

    if [[ -n "$win_user" ]] && [[ -d "/mnt/c/Users/${win_user}" ]]; then
        # Always overwrite to keep mirrored networking + DNS settings current
        cat > "$wslconfig" <<'WSLCONF'
[wsl2]
memory=8GB
processors=4
swap=2GB
networkingMode=mirrored
dnsTunneling=true
autoProxy=true

[experimental]
hostAddressLoopback=true
WSLCONF
        print_success ".wslconfig written at $wslconfig (mirrored networking enabled)"
    else
        print_warning "Could not detect Windows user. Create .wslconfig manually with networkingMode=mirrored"
    fi

    # Ensure /etc/wsl.conf has sane defaults
    if [[ ! -f /etc/wsl.conf ]]; then
        sudo tee /etc/wsl.conf > /dev/null <<'WSLSYS'
[boot]
systemd = true

[automount]
enabled = true
options = "metadata,umask=22,fmask=11"

[interop]
enabled = true
appendWindowsPath = true

[network]
generateResolvConf = true
WSLSYS
        print_success "/etc/wsl.conf created with sane defaults"
    else
        print_status "/etc/wsl.conf already exists — skipping"
    fi
}

# Detect Docker Desktop WSL integration
setup_docker_desktop() {
    print_status "Checking Docker Desktop integration..."
    if [[ -S /var/run/docker.sock ]] || command -v docker &> /dev/null; then
        print_success "Docker is available (Docker Desktop WSL integration detected)"
    else
        print_status "Docker not found. In Docker Desktop: Settings > Resources > WSL integration > enable this distro"
        print_status "(or set \"IntegratedWslDistros\": [\"$WSL_DISTRO_NAME\"] in %APPDATA%\\Docker\\settings-store.json)"
    fi
}

# Install Rust CLI tools via cargo-binstall (latest releases)
install_rust_tools() {
    print_status "Installing Rust CLI tools..."
    if ! command -v cargo &> /dev/null; then
        print_warning "Cargo not found, skipping Rust tools"
        return 0
    fi

    # Install cargo-binstall for faster binary installations
    if ! command -v cargo-binstall &> /dev/null; then
        curl -L --proto '=https' --tlsv1.2 -sSf https://raw.githubusercontent.com/cargo-bins/cargo-binstall/main/install-from-binstall-release.sh | bash
        print_success "cargo-binstall installed"
    fi

    local -a installer=(cargo binstall -y)
    if ! command -v cargo-binstall &> /dev/null; then
        installer=(cargo install)
    fi

    # tree-sitter-cli: required by nvim-treesitter `main` to build parsers
    for pkg in ripgrep fd-find bat eza zoxide du-dust procs sd tealdeer tokei bottom git-delta tree-sitter-cli cargo-watch cargo-edit cargo-update; do
        "${installer[@]}" "$pkg" || print_warning "Failed to install $pkg"
    done

    # Drop older apt copies so there is a single (latest) binary of each
    for p in ripgrep fd-find git-delta bat; do
        dpkg -s "$p" &>/dev/null && sudo apt remove -y "$p" >/dev/null 2>&1 || true
    done

    print_success "Rust CLI tools installed"
}

# Install dev tools
install_dev_tools() {
    print_status "Installing development tools..."

    if command -v npm &> /dev/null; then
        npm install -g typescript prettier \
            || print_warning "Some npm packages failed to install"
        print_success "Node.js global packages installed (default Node)"
    fi

    if command -v uv &> /dev/null; then
        for app in ruff mypy ipython; do
            uv tool install --upgrade "$app" >/dev/null 2>&1 || print_warning "Failed to install $app"
        done
        print_success "Python tools installed via uv"
    fi
}

# Install Android SDK (Linux-native for fast Gradle builds)
install_android_sdk() {
    print_status "Installing Android SDK (command-line tools)..."

    local sdk_root="$HOME/Android/Sdk"
    local cmdline_dir="$sdk_root/cmdline-tools"

    if [[ -f "$cmdline_dir/latest/bin/sdkmanager" ]]; then
        print_success "Android SDK command-line tools already installed"
    else
        # Latest command-line tools, resolved from Google's repository manifest
        local zip tmp
        zip=$(curl -fsSL https://dl.google.com/android/repository/repository2-3.xml \
            | grep -oE 'commandlinetools-linux-[0-9]+_latest\.zip' | sort -t- -k3 -n | tail -1)
        tmp=$(mktemp -d)
        if [[ -z "$zip" ]] || ! curl -fsSL -o "$tmp/ct.zip" "https://dl.google.com/android/repository/$zip"; then
            print_warning "Failed to download Android command-line tools"
            rm -rf "$tmp"; return 0
        fi
        mkdir -p "$cmdline_dir"
        unzip -qo "$tmp/ct.zip" -d "$tmp"
        # Google ships them under cmdline-tools/; sdkmanager expects cmdline-tools/latest/
        mv "$tmp/cmdline-tools" "$cmdline_dir/latest"
        rm -rf "$tmp"
        print_success "Android command-line tools installed ($zip)"
    fi

    export ANDROID_HOME="$sdk_root"
    export ANDROID_SDK_ROOT="$sdk_root"
    export JAVA_HOME="${JAVA_HOME:-/usr/lib/jvm/java-17-openjdk-amd64}"
    export PATH="$cmdline_dir/latest/bin:$PATH"

    yes | sdkmanager --licenses > /dev/null 2>&1 || true

    # Versions from React Native 0.88 (packages/react-native/gradle/libs.versions.toml).
    # Gradle downloads anything else a project pins. No emulator here: it runs on Windows.
    print_status "Installing Android SDK packages (platform 37, build-tools 37, NDK, CMake)..."
    sdkmanager --install \
        "platform-tools" \
        "platforms;android-37.0" \
        "build-tools;37.0.0" \
        "ndk;27.1.12297006" \
        "cmake;3.22.1" \
        >/dev/null 2>&1 || print_warning "Some SDK packages failed — run sdkmanager manually"

    print_success "Android SDK ready at $sdk_root"
    print_status "The emulator runs on Windows; adb/emulator wrappers come from dev/android.zsh"
    print_status "Windows side (JDK, cmdline-tools, emulator, AVD): platforms/wsl/windows-setup.ps1"
}

# Prompt to run Windows-side Android setup (only when interactive)
setup_windows_android() {
    local script_dir
    script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    local ps1_script="$script_dir/windows-setup.ps1"

    if [[ -f "$ps1_script" ]]; then
        local win_path
        win_path=$(wslpath -w "$ps1_script" 2>/dev/null)
        print_status "Windows-side Android setup script available at:"
        echo "  $win_path"
        echo ""
        if [[ ! -t 0 ]]; then
            print_status "Non-interactive run — skipped. Run manually from an elevated PowerShell:"
            echo "  powershell -ExecutionPolicy Bypass -File \"$win_path\""
            return 0
        fi
        read -rp "Run Windows setup now? (requires Admin PowerShell) [y/N] " answer
        if [[ "$answer" =~ ^[Yy]$ ]]; then
            powershell.exe -ExecutionPolicy Bypass -File "$win_path" || {
                print_warning "Windows setup failed or was not run as Admin."
                print_status "Run manually from an elevated PowerShell:"
                echo "  powershell -ExecutionPolicy Bypass -File \"$win_path\""
            }
        else
            print_status "Skipped. Run manually when ready:"
            echo "  powershell -ExecutionPolicy Bypass -File \"$win_path\""
        fi
    else
        print_warning "windows-setup.ps1 not found at $ps1_script"
    fi
}

# Windows integration
setup_windows_integration() {
    print_status "Setting up Windows integration..."
    if [[ ! -L ~/winhome ]] && [[ -d "/mnt/c/Users" ]]; then
        WIN_USER=$(cmd.exe /c "echo %USERNAME%" 2>/dev/null | tr -d '\r' || echo "")
        if [[ -n "$WIN_USER" ]] && [[ -d "/mnt/c/Users/$WIN_USER" ]]; then
            ln -sf "/mnt/c/Users/$WIN_USER" ~/winhome
            print_success "Windows home linked to ~/winhome"
        fi
    fi
}

# Main
main() {
    print_status "Starting WSL2 Ubuntu setup..."

    check_wsl
    update_system
    install_essential_packages
    install_neovim
    install_zinit
    install_oh_my_posh
    install_fastfetch
    install_rust
    install_fnm
    install_pnpm
    install_go
    install_uv
    install_win32yank
    install_ai_clis
    setup_shell
    setup_wsl_config
    setup_docker_desktop
    install_rust_tools
    install_dev_tools
    if [[ "${WITH_ANDROID:-0}" == "1" ]]; then
        install_java
        install_android_sdk
        setup_windows_android
    fi
    setup_windows_integration

    print_success "WSL2 setup complete!"
    echo "  - System packages, build tools, wslu, mDNS (avahi)"
    echo "  - ZSH + Zinit + Oh My Posh (Mako theme, shared with Windows)"
    echo "  - FNM + Node.js LTS ${NODE_EXTRA_VERSIONS:+(+ $NODE_EXTRA_VERSIONS)}, pnpm standalone, uv"
    echo "  - Claude Code + Codex CLI"
    echo "  - Rust toolchain + modern CLI tools (eza, bat, ripgrep, fd, zoxide, delta...)"
    echo "  - Neovim (latest stable) + Fastfetch (latest)"
    echo "  - Android SDK: ${WITH_ANDROID:-0} (WITH_ANDROID=1 to include)"
    echo "  - Windows integration (winhome, .wslconfig mirrored networking)"
    print_warning "Restart your terminal or run 'exec zsh'"
}

main "$@"
