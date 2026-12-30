# =============================================================================
# ~/.zshenv — read by EVERY zsh (interactive, login, scripts, `zsh -c`).
# Only cheap exports here: tools launched non-interactively (Gradle, Expo,
# Claude Code / Codex commands) need them, and .zshrc loads dev/* deferred.
# =============================================================================

typeset -U path PATH

# Java 17 (React Native / Gradle) + Android SDK
if [[ "$OSTYPE" == darwin* ]]; then
    _jdk="${HOMEBREW_PREFIX:-/opt/homebrew}/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home"
    export ANDROID_HOME="$HOME/Library/Android/sdk"
else
    for _jdk in /usr/lib/jvm/java-17-openjdk-amd64 /usr/lib/jvm/java-17-openjdk /usr/lib/jvm/java-17; do
        [[ -d "$_jdk" ]] && break
    done
    export ANDROID_HOME="$HOME/Android/Sdk"
fi
[[ -d "$_jdk" ]] && export JAVA_HOME="$_jdk" && path=("$JAVA_HOME/bin" $path)
unset _jdk
export ANDROID_SDK_ROOT="$ANDROID_HOME"
[[ -d "$ANDROID_HOME" ]] && path+=("$ANDROID_HOME/cmdline-tools/latest/bin" "$ANDROID_HOME/platform-tools" "$ANDROID_HOME/emulator")
