#!/bin/bash

hyprctl dispatch workspace 1
sleep 0.15
hyprctl dispatch exec "cursor --project /home/ripple/projects/chablyy-backend/"

sleep 0.2
hyprctl dispatch workspace 2
sleep 0.15
hyprctl dispatch exec "microsoft-edge-stable"

sleep 0.2
hyprctl dispatch workspace 3
sleep 0.15
hyprctl dispatch exec "cursor --project /home/ripple/projects/chablyy-frontend"

sleep 0.2
hyprctl dispatch workspace 4
sleep 0.15
hyprctl dispatch exec "cursor --project /home/ripple/projects/chablyy-backoffice"
