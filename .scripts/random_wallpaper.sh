#!/usr/bin/env bash
# Pick a random wallpaper for each monitor, rewrite hyprpaper.conf and restart hyprpaper.
set -e

WALLPAPER_DIR="$HOME/.wallpapers"
CURRENT_WALLPAPER_DIR="$WALLPAPER_DIR/current"
CONFIG="$HOME/.config/hypr/hyprpaper.conf"

# skip current/ — it holds copies of the active wallpapers
pick_random() {
  find "$WALLPAPER_DIR" -path "$CURRENT_WALLPAPER_DIR" -prune -o -type f \
    \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) -print | shuf -n 1
}

RANDOM_WALLPAPER_PRIMARY=$(pick_random)
RANDOM_WALLPAPER_SECONDARY=$(pick_random)

if [[ -z "$RANDOM_WALLPAPER_PRIMARY" ]]; then
  notify-send -a Wallpaper "No wallpapers found" "$WALLPAPER_DIR is empty"
  exit 1
fi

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

pkill -x hyprpaper 2>/dev/null || true
setsid hyprpaper >/dev/null 2>&1 &

# copies for IDE backgrounds (fixed names, so the IDE config never changes;
# image loaders read the real format, the .jpg name doesn't matter)
mkdir -p "$CURRENT_WALLPAPER_DIR"
cp "$RANDOM_WALLPAPER_PRIMARY" "$CURRENT_WALLPAPER_DIR/wallpaper_1.jpg"
cp "$RANDOM_WALLPAPER_SECONDARY" "$CURRENT_WALLPAPER_DIR/wallpaper_2.jpg"
