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
