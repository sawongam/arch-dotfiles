#!/bin/bash
sleep 1
export DISPLAY=:0
export XDG_RUNTIME_DIR=/run/user/1000
hyprctl keyword monitor "eDP-1,preferred,auto,1,rate:144"
