#!/bin/bash
# delete_wallpaper.sh <monitor>
# Reads the wallpaper path for <monitor> from hyprpaper.conf (block format),
# deletes that file, then rolls new random wallpapers.

MONITOR="${1:?usage: delete_wallpaper.sh <monitor>}"
CONFIG="$HOME/.config/hypr/hyprpaper.conf"

# inside the wallpaper { } block whose monitor matches, grab the path line
current=$(awk -v mon="$MONITOR" '
  /^[[:space:]]*monitor[[:space:]]*=/ { sub(/^[^=]*=[[:space:]]*/, ""); m = ($0 == mon) }
  /^[[:space:]]*path[[:space:]]*=/ && m { sub(/^[^=]*=[[:space:]]*/, ""); print; exit }
' "$CONFIG")

if [[ -n "$current" && -f "$current" ]]; then
  rm -- "$current"
  notify-send -a Wallpaper "Wallpaper deleted" "$(basename "$current")"
else
  notify-send -a Wallpaper "No wallpaper to delete" "Nothing found for $MONITOR"
fi

exec "$HOME/.scripts/random_wallpaper.sh"
