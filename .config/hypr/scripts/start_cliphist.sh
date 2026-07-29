#!/bin/bash
# Start clipboard history watchers if they aren't already running

pgrep -f 'wl-paste --type text --watch cliphist store' >/dev/null \
  || wl-paste --type text --watch cliphist store &

pgrep -f 'wl-paste --type image --watch cliphist store' >/dev/null \
  || wl-paste --type image --watch cliphist store &
