# Installed outside pacman/AUR

These don't show up in `pkglist.txt` / `aurlist.txt`, install them by hand after a fresh setup.

| Tool | How | Notes |
|---|---|---|
| Rust | `rustup` installer | `.cargo/env` is sourced in `.bashrc` / `.profile` |
| Flutter | `fvm` | versions in `flutter-versions.txt`, global one lives at `~/development/fvm/default` |
| Android SDK | `droidkit` | SDK at `~/development/android/sdk` |
| Shorebird | official install script | `~/.shorebird/bin` |
| Bun | official install script | |
| npm globals | `npm i -g $(cat npm-global.txt)` | prefix is `~/.npm-global` |
| Firebase CLI | standalone binary in `/usr/local/bin` | |

## Restore order

1. `sudo pacman -S --needed - < pkglist.txt`
2. install `yay`, then `yay -S --needed - < aurlist.txt`
3. copy configs from the repo into `~` and `/etc` (system files live under `etc/` and `usr/`)
4. `sudo grub-mkconfig -o /boot/grub/grub.cfg` and `sudo mkinitcpio -P` (grub + mkinitcpio configs changed)
5. `sudo udevadm control --reload` (udev rules)
6. enable services from `enabled-services.txt` / `enabled-user-services.txt`
7. the tools in the table above
