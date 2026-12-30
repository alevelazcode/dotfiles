#!/usr/bin/env bash
# settings.sh — window manager layout config (SRP: tiling behavior only)

# tile all windows using binary space partitioning
yabai -m config layout bsp

# new window spawns right (vertical split) or bottom (horizontal split), splits 50/50,
# and existing splits keep their ratio (hyper+e balances on demand)
yabai -m config window_placement second_child
yabai -m config split_type       auto
yabai -m config split_ratio      0.50
yabai -m config auto_balance     off

# padding + gaps
yabai -m config top_padding    12
yabai -m config bottom_padding 12
yabai -m config left_padding   12
yabai -m config right_padding  12
yabai -m config window_gap     12
