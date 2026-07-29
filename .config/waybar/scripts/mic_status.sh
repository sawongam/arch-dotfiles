#!/bin/bash
# Show mic icon only when an app is actively capturing audio

if pactl list source-outputs short 2>/dev/null | grep -q .; then
  printf '%s\n' '{"text":"󰍬","tooltip":"Microphone in use","class":"active"}'
  exit 0
fi

# PipeWire fallback (some apps don't show up in pactl source-outputs)
if pw-dump 2>/dev/null | grep -q '"media.class": "Stream/Input/Audio"'; then
  printf '%s\n' '{"text":"󰍬","tooltip":"Microphone in use","class":"active"}'
  exit 0
fi

printf '%s\n' '{"text":"","class":"idle"}'
