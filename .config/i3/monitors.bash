#!/bin/bash

# Detect current screen configuration (skip when already called from an autorandr hook)
[ -z "$AUTORANDR_CURRENT_PROFILE" ] && autorandr --change > /dev/null 2>&1

# Get primary and secondary monitor names
primary=$(xrandr --listmonitors | tail -n +2 | awk '$2 ~ /^\+\*/ {print $NF; exit}')
secondary=$(xrandr --listmonitors | tail -n +2 | awk '$2 !~ /^\+\*/ {print $NF; exit}')

# If no secondary detected, default to primary
if [[ -z "$secondary" ]]; then
  secondary="$primary"
fi

sed -i \
  -e "s/^set \$primaryMonitor.*/set \$primaryMonitor $primary/" \
  -e "s/^set \$secondaryMonitor.*/set \$secondaryMonitor $secondary/" \
  ~/.config/i3/monitors.conf


current_workspace=$(i3-msg -t get_workspaces | jq -r '.[] | select(.focused==true) | .name')

i3-msg "workspace 1; move workspace to output $primary"
i3-msg "workspace 2; move workspace to output $primary"
i3-msg "workspace 3; move workspace to output $primary"

i3-msg "workspace 4; move workspace to output $secondary"
i3-msg "workspace 5; move workspace to output $secondary"
i3-msg "workspace 6; move workspace to output $secondary"

i3-msg "workspace $current_workspace"