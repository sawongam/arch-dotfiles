#!/bin/bash
# pods        connect to the first reachable device in DEVICES (priority order)
# pods off    disconnect everything and power the radio down

TIMEOUT=15

# every paired device that can play audio, in bluetoothctl's listing order
load_devices() {
  DEVICES=()
  local mac
  while read -r _ mac _; do
    bluetoothctl info "$mac" 2>/dev/null | grep -q "Audio Sink" && DEVICES+=("$mac")
  done < <(bluetoothctl devices Paired 2>/dev/null)
}

is_connected() { bluetoothctl info "$1" 2>/dev/null | grep -q "Connected: yes"; }

ensure_controller() {
  rfkill unblock bluetooth 2>/dev/null
  systemctl is-active --quiet bluetooth || sudo systemctl start bluetooth || return 1
  for _ in {1..20}; do
    bluetoothctl show 2>/dev/null | grep -q "^Controller" && break
    sleep 0.25
  done
  bluetoothctl show 2>/dev/null | grep -q "^Controller" || return 1
  bluetoothctl power on >/dev/null 2>&1
}

set_sink() {
  local mac=${1//:/_} sink
  for _ in {1..20}; do
    sink=$(pactl list short sinks | awk -v m="$mac" '$2 ~ m {print $2; exit}')
    if [[ -n $sink ]]; then
      pactl set-default-sink "$sink" && echo "Audio -> $sink"
      return
    fi
    sleep 0.25
  done
  echo "Connected, but no audio sink appeared yet"
}

if [[ $1 == off ]]; then
  systemctl is-active --quiet bluetooth || { echo "Bluetooth already off"; exit 0; }
  load_devices
  for d in "${DEVICES[@]}"; do
    is_connected "$d" && bluetoothctl disconnect "$d" >/dev/null 2>&1
  done
  bluetoothctl power off >/dev/null 2>&1
  echo "Bluetooth off"
  exit 0
fi

ensure_controller || { echo "No Bluetooth controller (service down or adapter missing)"; exit 1; }

load_devices
[[ ${#DEVICES[@]} -gt 0 ]] || { echo "No paired audio devices; pair one first"; exit 1; }

# trusted devices can reconnect on their own later; idempotent
for d in "${DEVICES[@]}"; do bluetoothctl trust "$d" >/dev/null 2>&1; done

winner=
for d in "${DEVICES[@]}"; do
  if is_connected "$d"; then winner=$d; echo "Already connected to $d"; break; fi
done

if [[ -z $winner ]]; then
  tmp=$(mktemp -d)
  trap 'kill $(jobs -p) 2>/dev/null; rm -rf "$tmp"' EXIT

  # race all devices in parallel; one that is out of range can't stall the rest
  for d in "${DEVICES[@]}"; do
    (
      timeout "$TIMEOUT" bluetoothctl connect "$d" >"$tmp/${d//:/_}.log" 2>&1
      is_connected "$d" && touch "$tmp/${d//:/_}.ok"
    ) &
  done

  for _ in $(seq $((TIMEOUT * 5 + 10))); do
    for d in "${DEVICES[@]}"; do
      [[ -e $tmp/${d//:/_}.ok ]] && { winner=$d; break 2; }
    done
    [[ -z $(jobs -r) ]] && break
    sleep 0.2
  done

  if [[ -z $winner ]]; then
    echo "Failed to connect:"
    for d in "${DEVICES[@]}"; do
      echo "  $d: $(grep -E 'Failed|not available|Connection successful' "$tmp/${d//:/_}.log" | tail -1)"
    done
    exit 1
  fi

  # winner takes it: drop any other device that also came up
  for d in "${DEVICES[@]}"; do
    [[ $d != "$winner" ]] && bluetoothctl disconnect "$d" >/dev/null 2>&1
  done
  echo "Connected to $winner"
fi

set_sink "$winner"
