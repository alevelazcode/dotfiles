#!/usr/bin/env bash
# mouse.sh — mouse interaction config (SRP: pointer behavior only)

# move the pointer to the window that gets focus
yabai -m config mouse_follows_focus on

# hold alt to drag windows (ctrl+click is macOS' right-click)
yabai -m config mouse_modifier alt

# alt + left-click drag  -> move window
yabai -m config mouse_action1 move
# alt + right-click drag -> resize window
yabai -m config mouse_action2 resize

# drop a window onto another -> swap them
yabai -m config mouse_drop_action swap
