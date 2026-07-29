#!/bin/bash
# Pick from clipboard history and copy selection back to the clipboard

selection=$(cliphist list | wofi --dmenu --prompt "Clipboard" --width 40% --height 50%)
[ -n "$selection" ] || exit 0
printf '%s' "$selection" | cliphist decode | wl-copy
