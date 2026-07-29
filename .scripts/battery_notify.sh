#!/bin/bash
# Notify once when battery drops to 30% / 15% while discharging.

BATTERY="${BATTERY:-/sys/class/power_supply/BAT0}"
STATE_FILE="${XDG_RUNTIME_DIR:-/tmp}/battery-notify.state"
LOW=30
CRITICAL=15

[[ -r "$BATTERY/capacity" && -r "$BATTERY/status" ]] || exit 0

capacity=$(<"$BATTERY/capacity")
status=$(<"$BATTERY/status")

# Reset when charging or back above the low threshold.
if [[ "$status" != "Discharging" ]] || (( capacity > LOW )); then
  rm -f "$STATE_FILE"
  exit 0
fi

notified=$(<"$STATE_FILE" 2>/dev/null || true)

if (( capacity <= CRITICAL )) && [[ "$notified" != "critical" ]]; then
  notify-send -u critical -a Battery -i battery-empty-symbolic \
    "Battery critical" "Only ${capacity}% left — plug in now."
  echo critical >"$STATE_FILE"
elif (( capacity <= LOW )) && [[ -z "$notified" ]]; then
  notify-send -u critical -a Battery -i battery-caution-symbolic \
    "Battery low" "Battery is at ${capacity}%. Plug in soon."
  echo low >"$STATE_FILE"
fi
