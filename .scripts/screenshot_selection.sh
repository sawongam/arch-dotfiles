#!/bin/bash

DIR="$HOME/screenshots"
mkdir -p "$DIR"

FILE_NAME="screenshot-$(date +%Y-%m-%d_%H-%M-%S).png"
FILE_PATH="$DIR/$FILE_NAME"

grim -g "$(slurp)" - | tee "$FILE_PATH" | wl-copy

notify-send -a Screenshot -i "$FILE_PATH" "Screenshot saved" "$FILE_NAME"