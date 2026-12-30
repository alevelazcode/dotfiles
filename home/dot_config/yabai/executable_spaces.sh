#!/usr/bin/env bash
# spaces.sh — what each desktop is for (SRP: space identity and per-space layout).
# Also run by signals.sh whenever spaces or displays change, so it must stay idempotent.
#
# With SIP enabled yabai can label, lay out and move windows between spaces, but cannot
# create, destroy or focus them. So:
#   * keep (at least) these six desktops in Mission Control; extra ones stay unused
#   * switch desktops with macOS' own ctrl+1..6 (enabled by the darwin defaults script)
#   * move the focused window with hyper+1..6 (skhd/bindings/move.skhd)
# Labels make rules and bindings independent of indices; "Automatically rearrange Spaces"
# stays off (defaults script) so ctrl+N always lands on the same desktop.

spaces=(
  term    # 1  terminal
  web     # 2  browsers
  code    # 3  editors, IDEs, API/DB clients, design
  chat    # 4  Slack, Teams, Discord, Telegram, WhatsApp, Outlook  (stack layout)
  media   # 5  Spotify, video
  office  # 6  documents, AI assistants, translation
)

for i in "${!spaces[@]}"; do
  index=$((i + 1))
  if yabai -m query --spaces --space "$index" >/dev/null 2>&1; then
    yabai -m space "$index" --label "${spaces[$i]}"
  else
    echo "yabai: desktop $index (${spaces[$i]}) is missing: add it in Mission Control" >&2
  fi
done

# Chat apps are read one at a time: stack them full-size, cycle with alt+n / alt+p
yabai -m config --space chat layout stack 2>/dev/null || true
