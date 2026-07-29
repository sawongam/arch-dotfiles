#!/bin/bash
# Show camera icon only when an app is actively capturing video

if pw-dump 2>/dev/null | grep -q '"media.class": "Stream/Input/Video"'; then
  printf '%s\n' '{"text":"󰄀","tooltip":"Camera in use","class":"active"}'
  exit 0
fi

# Fallback: process holding a V4L2 device open
if fuser /dev/video0 /dev/video1 >/dev/null 2>&1; then
  printf '%s\n' '{"text":"󰄀","tooltip":"Camera in use","class":"active"}'
  exit 0
fi

printf '%s\n' '{"text":"","class":"idle"}'
