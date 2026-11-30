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
  .config/wireplumber/wireplumber.conf.d/51-no-autoswitch.conf
  .ideavimrc
  .profile
)

# folders, relative to $HOME (mirrored: files removed live are removed here)
DIRS=(
  .scripts
  .config/hypr/scripts
  .config/waybar/scripts
)

# system files, copied to the same path inside the repo (/etc/x -> etc/x).
# Never add fstab, passwd/shadow, NetworkManager connections or anything with secrets.
SYSTEM_FILES=(
  /etc/greetd/config.toml
  /etc/greetd/tuigreet.toml
  /etc/pam.d/greetd
  /etc/udev/rules.d/99-kbd-backlight-color.rules
  /etc/udev/rules.d/99-refresh-rate.rules
  /usr/local/bin/set-refresh-60.sh
  /usr/local/bin/set-refresh-144.sh
  /etc/tlp.conf
  /etc/bluetooth/main.conf
  /etc/systemd/resolved.conf
  /etc/pacman.conf
  /etc/default/grub
  /etc/mkinitcpio.conf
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
for f in "${SYSTEM_FILES[@]}"; do copy "$f" "$REPO/${f#/}"; done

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
  systemctl --user list-unit-files --state=enabled --no-legend --no-pager \
    | awk '{print $1}' >"$REPO/packages/enabled-user-services.txt"
  # tools installed outside pacman (see packages/manual-installs.md)
  if command -v npm &>/dev/null; then
    npm ls -g --depth=0 --parseable 2>/dev/null | tail -n +2 | xargs -rn1 basename >"$REPO/packages/npm-global.txt"
  fi
  if command -v cargo &>/dev/null; then
    cargo install --list 2>/dev/null | awk '/^[^ ]/ {print $1}' >"$REPO/packages/cargo.txt"
    [[ -s $REPO/packages/cargo.txt ]] || rm -f "$REPO/packages/cargo.txt"
  fi
  if [[ -d $HOME/development/fvm/versions ]]; then
    ls "$HOME/development/fvm/versions" >"$REPO/packages/flutter-versions.txt"
  fi
fi

# leak check: warn about anything that looks private before you commit
echo
leaks=$(cd "$REPO" && git ls-files -co --exclude-standard -- . ':!.wallpapers' ':!sync.sh' \
  | xargs -d '\n' grep -nIE \
    -e '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' \
    -e '(ghp_|gho_|github_pat_|sk-[A-Za-z0-9]{20}|AKIA[0-9A-Z]{16}|xox[bp]-|AIza[0-9A-Za-z_-]{30})' \
    -e 'BEGIN [A-Z ]*PRIVATE KEY' \
    -e '(password|passwd|secret|api[_-]?key|token)[[:space:]]*[:=][[:space:]]*[^[:space:]]{6,}' \
    -e '([0-9A-F]{2}:){5}[0-9A-F]{2}' 2>/dev/null || true)
if [[ -n $leaks ]]; then
  echo "!! Possible private data, check before committing:"
  echo "$leaks" | sed 's/^/   /'
else
  echo "leak check: clean"
fi

((DRY)) || { echo; git -C "$REPO" status --short -- . ':!.wallpapers'; }
