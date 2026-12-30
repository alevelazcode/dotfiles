# Environment for every zsh, including non-interactive ones (Gradle, Expo, AI agents).
# Cheap exports only — no subprocesses. Sourced by ~/.zshenv and again by .zprofile,
# because macOS' /etc/zprofile (path_helper) reorders PATH for login shells.

typeset -U path PATH

# WSL: drop the inherited Windows PATH (~50 dirs on /mnt/c over 9P make every command
# lookup and PATH hash slow). The Windows tools used from Linux are symlinked into
# ~/.local/bin by chezmoi (cmd.exe, powershell.exe, explorer.exe, clip.exe, win32yank.exe...).
[[ -n $WSL_DISTRO_NAME ]] && path=(${path:#/mnt/*})

export EDITOR=nvim VISUAL=nvim PAGER=less
export LANG=en_US.UTF-8

if [[ -x /opt/homebrew/bin/brew ]]; then
  export HOMEBREW_PREFIX=/opt/homebrew
  path=("$HOMEBREW_PREFIX/bin" "$HOMEBREW_PREFIX/sbin" $path)
fi

# mise shims give non-interactive shells the toolchain; interactive shells switch
# to `mise activate` (conf.d/40-tools.zsh), which also honours per-project versions.
path=("$HOME/.local/bin" "$XDG_DATA_HOME/mise/shims" "$HOME/.cargo/bin" $path)

# .NET apphosts (Roslyn LS, csharpier, dotnet tools) locate the runtime through DOTNET_ROOT
[[ -d $XDG_DATA_HOME/mise/dotnet-root ]] && export DOTNET_ROOT="$XDG_DATA_HOME/mise/dotnet-root"

# Java 17 (React Native / Gradle) + Android SDK
if [[ $OSTYPE == darwin* ]]; then
  _jdk="${HOMEBREW_PREFIX:-/opt/homebrew}/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home"
  export ANDROID_HOME="$HOME/Library/Android/sdk"
else
  _jdk=/usr/lib/jvm/java-17-openjdk-amd64
  export ANDROID_HOME="$HOME/Android/Sdk"
fi
[[ -d $_jdk ]] && export JAVA_HOME=$_jdk && path=("$JAVA_HOME/bin" $path)
unset _jdk
export ANDROID_SDK_ROOT=$ANDROID_HOME
[[ -d $ANDROID_HOME ]] && path+=(
  "$ANDROID_HOME/cmdline-tools/latest/bin"
  "$ANDROID_HOME/platform-tools"
  "$ANDROID_HOME/emulator"
)
