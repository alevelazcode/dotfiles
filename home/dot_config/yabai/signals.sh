#!/usr/bin/env bash
# signals.sh — react to window-server events (SRP: event hooks only).
# Labelled, so re-adding on reload replaces them instead of stacking duplicates.

config_dir="${HOME}/.config/yabai"

# Closing the focused window or quitting an app leaves macOS with nothing focused:
# focus the window under the pointer, else the most recent one on this desktop.
refocus='yabai -m query --windows --window >/dev/null 2>&1 || yabai -m window --focus mouse >/dev/null 2>&1 || yabai -m window --focus recent >/dev/null 2>&1'
yabai -m signal --add label=refocus_window event=window_destroyed active=yes action="$refocus"
yabai -m signal --add label=refocus_app    event=application_terminated  action="$refocus"

# Desktops added, removed or reordered (or a display plugged in): re-apply the labels
for event in space_created space_destroyed display_added display_removed; do
  yabai -m signal --add label="relabel_${event}" event="$event" action="${config_dir}/spaces.sh"
done
