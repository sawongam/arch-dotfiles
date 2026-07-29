#!/bin/bash

DEVICE1="5C:FB:7C:B1:DF:49"
DEVICE2="EA:43:80:DF:A1:39"

sudo systemctl start bluetooth
sleep 1

connect_device () {
  bluetoothctl <<EOF | grep -q "Connection successful"
power on
connect $1
quit
EOF
}

if connect_device "$DEVICE1"; then
  echo "Connected to $DEVICE1"
elif connect_device "$DEVICE2"; then
  echo "Connected to $DEVICE2"
else
  echo "Failed to connect to both devices"
fi