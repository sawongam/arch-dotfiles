# #!/bin/bash

# # Directory containing wallpapers
# WALLPAPER_DIR="$HOME/.wallpapers"

# # Directory to store the current wallpapers
# CURRENT_WALLPAPER_DIR="$HOME/.wallpapers/current"

# # Randomly select a wallpaper for each display
# RANDOM_WALLPAPER_PRIMARY=$(find "$WALLPAPER_DIR" -type f \( -iname "*.jpg" -o -iname "*.png" -o -iname "*.jpeg" \) | shuf -n 1)
# RANDOM_WALLPAPER_SECONDARY=$(find "$WALLPAPER_DIR" -type f \( -iname "*.jpg" -o -iname "*.png" -o -iname "*.jpeg" \) | shuf -n 1)

# # Update Hyprpaper config
# cat > "$HOME/.config/hypr/hyprpaper.conf" <<EOF
# ipc = off

# wallpaper {
#     monitor = eDP-1
#     path = $RANDOM_WALLPAPER_PRIMARY
#     fit_mode = contain
# }

# wallpaper {
#     monitor = HDMI-A-1
#     path = $RANDOM_WALLPAPER_SECONDARY
#     fit_mode = contain
# }
# EOF

# # Kill any running instance of Hyprpaper
# pkill -f hyprpaper

# # Start Hyprpaper with the new configuration
# hyprpaper

# # Copy the selected wallpapers to the current wallpaper directory with correct extensions [For IDEs]
# cp "$RANDOM_WALLPAPER_PRIMARY" "$CURRENT_WALLPAPER_DIR/wallpaper_1.jpg"
# cp "$RANDOM_WALLPAPER_SECONDARY" "$CURRENT_WALLPAPER_DIR/wallpaper_2.jpg"


#!/usr/bin/env bash
set -e

WALLPAPER_DIR="$HOME/.wallpapers"
CURRENT_WALLPAPER_DIR="$HOME/.wallpapers/current"
CONFIG="$HOME/.config/hypr/hyprpaper.conf"

cleanup() {
  pkill hyprpaper 2>/dev/null || true
  exit 0
}

trap cleanup SIGINT SIGTERM

pick_random() {
  find "$WALLPAPER_DIR" -type f \( -iname "*.jpg" -o -iname "*.png" -o -iname "*.jpeg" \) | shuf -n 1
}

RANDOM_WALLPAPER_PRIMARY=$(pick_random)
RANDOM_WALLPAPER_SECONDARY=$(pick_random)

cat > "$CONFIG" <<EOF
ipc = off

wallpaper {
    monitor = eDP-1
    path = $RANDOM_WALLPAPER_PRIMARY
    fit_mode = contain
}

wallpaper {
    monitor = HDMI-A-1
    path = $RANDOM_WALLPAPER_SECONDARY
    fit_mode = contain
}
EOF

pkill hyprpaper 2>/dev/null || true

# run in background like a daemon should be
hyprpaper &

sleep 0.3

cp "$RANDOM_WALLPAPER_PRIMARY" "$CURRENT_WALLPAPER_DIR/wallpaper_1.jpg"
cp "$RANDOM_WALLPAPER_SECONDARY" "$CURRENT_WALLPAPER_DIR/wallpaper_2.jpg"
