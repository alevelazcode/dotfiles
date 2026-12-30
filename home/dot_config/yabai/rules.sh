#!/usr/bin/env bash
# rules.sh — windows yabai should not tile (SRP: unmanaged apps only).
# One anchored regex per group keeps the rule list short and the matching cheap.

join() { local IFS='|'; echo "$*"; }

# Utilities, menu-bar apps, launchers, remote desktops, games: small or self-sized windows
floating_apps=(
  "System Settings" "System Information" "Activity Monitor" "Calculator" "Archive Utility"
  "App Store" "Software Update" "Installer" "Font Book" "Digital Color Meter" "Screenshot"
  "Raycast" "1Password" "Password Manager by F-Secure" "Rocket" "Pika" "SF Symbols"
  "NordVPN" "Tailscale" "Norton" "CleanMyMac X" "iStat Menus" "Speedtest" "Mouse Jiggler"
  "Elgato Control Center" "Elgato Stream Deck" "Hue Sync" "Wootility" "Clipboard Remote"
  "flipclock" "Dusklight" "Ollama" "Hammerspoon" "skhd"
  "RustDesk" "RealVNC Viewer" "RealVNC Server"
  "Steam" "Steam Helper" "Battle.net" "CurseForge"
  "Simulator" "qemu-system-aarch64"          # iOS simulator, Android emulator
)
yabai -m rule --add label=floating_apps app="^($(join "${floating_apps[@]}"))$" manage=off

# Transient windows inside tiled apps
yabai -m rule --add label=pip          title="^Picture[- ]in[- ]Picture$" manage=off
yabai -m rule --add label=finder_ops   app="^Finder$" title="^(Copy|Move|Connect to Server|.* Info)$" manage=off
yabai -m rule --add label=app_settings title="^(Settings|Preferences)$" manage=off
