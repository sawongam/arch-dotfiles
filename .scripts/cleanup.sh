#!/bin/bash
# Free up disk space. Only removes things that regenerate on their own.
#
#   cleanup.sh             safe clean: caches, logs, trash, old package versions
#   cleanup.sh --deep      + Gradle caches, pub cache, Docker leftovers
#   cleanup.sh --dry-run   show what would be removed (and how big) without deleting
#   cleanup.sh --no-sudo   skip everything that needs root
#
# Flags can be combined, e.g. `cleanup.sh --deep --dry-run`.

DRY=0 DEEP=0 ROOT=1
for arg in "$@"; do
  case $arg in
    -n|--dry-run) DRY=1 ;;
    -d|--deep)    DEEP=1 ;;
    --no-sudo)    ROOT=0 ;;
    -h|--help)    sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Unknown option: $arg (see --help)"; exit 1 ;;
  esac
done

shopt -s nullglob
has() { command -v "$1" &>/dev/null; }
section() { echo; echo "-> $1"; }

# clean <label> <paths...>  — report size, then delete (unless dry run)
clean() {
  local label=$1; shift
  local paths=() p
  for p in "$@"; do [[ -e $p || -L $p ]] && paths+=("$p"); done
  ((${#paths[@]})) || return 0
  local size; size=$($SUDO du -sch -- "${paths[@]}" 2>/dev/null | tail -1 | cut -f1)
  if ((DRY)); then
    printf '   [dry] %-38s %s\n' "$label" "$size"
  else
    $SUDO rm -rf -- "${paths[@]}"
    printf '   %-44s %s\n' "$label" "$size"
  fi
}
clean_root() { ((ROOT)) && SUDO=sudo clean "$@"; }

# run <cmd...>  — run a cleanup command, or just print it in dry-run mode
run() { if ((DRY)); then echo "   [dry] would run: $*"; else "$@"; fi; }

# all but the newest $1 entries of the given paths (by mtime)
all_but_newest() { local keep=$1; shift; (($#)) && ls -1dt -- "$@" | tail -n +$((keep + 1)); }

if ((ROOT)); then
  sudo -v || { echo "sudo failed — rerun with --no-sudo to skip root tasks"; exit 1; }
fi

before=$(df --output=avail -B1 / | tail -1)
echo "=== Cleanup $( ((DRY)) && echo '(DRY RUN) ')$( ((DEEP)) && echo '(deep) ')==="
df -h / | tail -1

### System (root)
if ((ROOT)); then
  section "Pacman package cache"
  if has paccache; then
    run sudo paccache -rk1 -q     # keep only the installed version
    run sudo paccache -ruk0 -q    # drop cached pkgs of uninstalled packages
  else
    run sudo pacman -Sc --noconfirm
  fi

  section "Journal logs (keep 7 days / 200M max)"
  run sudo journalctl --vacuum-time=7d --vacuum-size=200M -q

  section "Crash dumps"
  clean_root "systemd coredumps" /var/lib/systemd/coredump/*
fi

### AUR helpers
section "AUR build caches"
clean "yay cache" ~/.cache/yay
clean "paru cache" ~/.cache/paru

### Trash & thumbnails
section "Trash & thumbnails"
clean "Trash" ~/.local/share/Trash/files ~/.local/share/Trash/info
clean "Thumbnails" ~/.cache/thumbnails

### Browsers — cache only, cookies/logins are left alone
section "Browser caches"
clean "Firefox cache" ~/.cache/mozilla/firefox/*/cache2
clean "Chrome cache" ~/.cache/google-chrome
clean "Chromium cache" ~/.cache/chromium
clean "Edge cache" ~/.cache/microsoft-edge

### Electron apps (Cursor, VS Code, Discord, Postman, ...)
section "Editor & Electron app caches"
clean "Chromium caches in ~/.config/*" ~/.config/*/Cache ~/.config/*/"Code Cache" ~/.config/*/GPUCache ~/.config/*/DawnCache
clean "VS Code cached VSIXs" ~/.config/Code/CachedExtensionVSIXs
mapfile -t old < <(all_but_newest 2 ~/.config/Cursor/CachedData/*/)
clean "Old Cursor versions" "${old[@]}"
mapfile -t old < <(all_but_newest 2 ~/.config/Code/CachedData/*/)
clean "Old VS Code versions" "${old[@]}"

### Android Studio — config/caches of old versions
section "Old Android Studio versions"
for base in ~/.config/Google ~/.local/share/Google ~/.cache/Google; do
  mapfile -t old < <(printf '%s\n' "$base"/AndroidStudio* | sort -V | head -n -1)
  clean "$base (old)" "${old[@]}"
done

### Dev tool caches
section "Dev tool caches"
if has npm; then
  size=$(du -sh ~/.npm/_cacache 2>/dev/null | cut -f1)
  run npm cache clean --force --loglevel=error
  ((DRY)) || printf '   %-44s %s\n' "npm cache" "${size:-0}"
  # npx packages unused for a week (skips ones a running MCP server is using)
  mapfile -t old < <(find ~/.npm/_npx -mindepth 1 -maxdepth 1 -type d -mtime +7 2>/dev/null)
  clean "npx cache (older than 7 days)" "${old[@]}"
fi
has pip && { run pip cache purge -q 2>/dev/null; }
has yarn && run yarn cache clean --silent
has pnpm && run pnpm store prune
has go && run go clean -cache
clean "Cargo downloaded crates" ~/.cargo/registry/cache
clean "Dart analyzer cache" ~/.dartServer
clean "Gradle daemon logs & tmp" ~/.gradle/daemon ~/.gradle/.tmp

### Deep clean — costs a slower first build afterwards
if ((DEEP)); then
  section "Deep: Gradle & Flutter caches"
  has gradle && ! ((DRY)) && gradle --stop &>/dev/null
  clean "Gradle caches" ~/.gradle/caches
  clean "Gradle wrapper distributions" ~/.gradle/wrapper/dists
  clean "Pub cache (run 'flutter pub get' after)" ~/.pub-cache

  if has docker && docker info &>/dev/null; then
    section "Deep: Docker"
    run docker system prune -f
  fi
fi

### Orphans — listed, removed only if you say yes
section "Orphaned packages"
orphans=$(pacman -Qtdq 2>/dev/null)
if [[ -z $orphans ]]; then
  echo "   none"
else
  echo "$orphans" | sed 's/^/   /'
  if ((ROOT && !DRY)) && [[ -t 0 ]]; then
    read -rp "   Remove these? [y/N] " ans
    [[ $ans == [yY]* ]] && sudo pacman -Rns --noconfirm $orphans
  fi
fi

### Summary
after=$(df --output=avail -B1 / | tail -1)
echo
echo "=== Done ==="
df -h / | tail -1
((DRY)) || echo "Freed: $(numfmt --to=iec $((after - before)))"
echo
echo "Biggest folders in ~:"
du -xh --max-depth=1 ~ 2>/dev/null | sort -hr | sed -n '2,9p' | sed 's/^/   /'
((DEEP)) || echo -e "\nTip: run with --deep to also clear Gradle/pub caches and Docker leftovers."
