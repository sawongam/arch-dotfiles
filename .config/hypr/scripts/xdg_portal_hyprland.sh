#!/bin/bash
# Hand the Wayland session env to systemd/D-Bus so xdg-desktop-portal(-hyprland)
# can be D-Bus activated (screen sharing, file pickers). No manual killing needed.

dbus-update-activation-environment --systemd \
  WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE HYPRLAND_INSTANCE_SIGNATURE
