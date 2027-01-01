#!/usr/bin/env bash
# workspaces.sh — app -> desktop routing (SRP: window routing only).
# Targets are labels from spaces.sh; the leading ^ follows the window, so opening an app
# from anywhere takes you to its desktop. Needs yabai >= 7.1.25 (cross-space moves with SIP).

join() { local IFS='|'; echo "$*"; }

route() { # route <label> <app>...
  local space=$1; shift
  yabai -m rule --add label="route_${space}" app="^($(join "$@"))$" space="^${space}"
}

route term   "[Gg]hostty"      # Ghostty reports its process name, lowercase
route web    "Zen" "Safari" "Firefox" "Google Chrome" "Microsoft Edge"
route code   "Zed" "Code" "Cursor" "Xcode" "Android Studio" "Docker Desktop" \
             "Postman" "Insomnia" "MongoDB Compass" "Sourcetree" "Figma" "Orca"
route chat   "Slack" "Microsoft Teams" "Discord" "Telegram" "Microsoft Outlook" "Mail"
route media  "Spotify" "Prime Video" "CapCut" "Music" "X"
route office "Microsoft Word" "Microsoft Excel" "Microsoft PowerPoint" "Notes" \
             "ChatGPT" "Claude" "DeepL"

# WhatsApp's app name carries a leading U+200E (LTR mark): match it by suffix
yabai -m rule --add label=route_chat_whatsapp app="WhatsApp$" space="^chat"
