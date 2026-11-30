#!/usr/bin/env bash
# Copy the live configs from this machine into the repo.
#
#   ./sync.sh            copy everything in the lists below, then show git status
#   ./sync.sh --dry-run  only show what would change
#
# Only paths listed here are synced. Folders are mirrored, so a script you
# deleted on the system is deleted from the repo too. Wallpapers are not touched.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY=0
[[ ${1:-} == -n || ${1:-} == --dry-run ]] && DRY=1

# single files, relative to $HOME
FILES=(
  .bashrc
  .bash_profile
  .config/hypr/hyprland.lua
  .config/hypr/hyprpaper.conf
  .config/kitty/kitty.conf
  .config/kitty/current-theme.conf
  .config/mako/config
  .config/swaylock/config
  .config/wofi/config
  .config/wofi/style.css
  .config/waybar/config
  .config/waybar/style.css
  .config/Thunar/accels.scm
  .config/Thunar/uca.xml
  .config/xfce4/xfconf/xfce-perchannel-xml/thunar.xml
  .config/mimeapps.list
  .config/htop/htoprc
  .config/zed/keymap.json
  .config/zed/settings.json
  .config/systemd/user/battery-notify.service
  .config/systemd/user/battery-notify.timer
)

# folders, relative to $HOME (mirrored: files removed live are removed here)
DIRS=(
  .scripts
  .config/hypr/scripts
  .config/waybar/scripts
)

# system files, copied into etc/ in the repo
SYSTEM_FILES=(
  /etc/greetd/config.toml
  /etc/greetd/tuigreet.toml
)

# never copy backups and leftovers
EXCLUDES=(--exclude '*.bak' --exclude '*.bak[0-9]*' --exclude '*.pre-*'
          --exclude '*.tmp*' --exclude '__pycache__')

copy() { # copy <src> <dest>
  if [[ ! -e $1 ]]; then
    echo "skip (missing): $1"
  elif ((DRY)); then
    if [[ ! -e $2 ]]; then echo "new:     ${2#"$REPO"/}"
    elif ! cmp -s "$1" "$2"; then echo "changed: ${2#"$REPO"/}"; fi
  else
    mkdir -p "$(dirname "$2")"
    cp -p "$1" "$2"
  fi
}

mirror() { # mirror <src dir> <dest dir>
  [[ -d $1 ]] || { echo "skip (missing): $1"; return; }
  local opts=(-a --delete "${EXCLUDES[@]}")
  if ((DRY)); then
    opts+=(--dry-run --out-format='%i %n')
    [[ -d $2 ]] || { echo "new:     ${2#"$REPO"/}/"; return; }
  fi
  mkdir -p "$2"
  rsync "${opts[@]}" "$1/" "$2/"
}

for f in "${FILES[@]}"; do copy "$HOME/$f" "$REPO/$f"; done
for d in "${DIRS[@]}"; do mirror "$HOME/$d" "$REPO/$d"; done
for f in "${SYSTEM_FILES[@]}"; do copy "$f" "$REPO/etc/${f#/etc/}"; done

# the old hyprlang-format wallpaper script in hypr/scripts is dead
# (the real one is .scripts/random_wallpaper.sh), keep it out of the repo
((DRY)) || rm -f "$REPO/.config/hypr/scripts/random_wallpaper.sh"

# package lists and enabled services
if ((DRY)); then
  echo "would regenerate packages/{pkglist,aurlist,enabled-services}.txt"
else
  mkdir -p "$REPO/packages"
  pacman -Qqen >"$REPO/packages/pkglist.txt"   # official repo packages
  pacman -Qqem >"$REPO/packages/aurlist.txt"   # AUR / foreign packages
  systemctl list-unit-files --state=enabled --no-legend --no-pager \
    | awk '{print $1}' >"$REPO/packages/enabled-services.txt"
  echo
  git -C "$REPO" status --short -- . ':!.wallpapers'
fi
