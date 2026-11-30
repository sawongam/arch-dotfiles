<div align="center">

# 🌌 arch-dotfiles

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://readme-typing-svg.herokuapp.com?font=Fira+Code&size=20&pause=1000&color=58A6FF&center=true&vCenter=true&width=650&lines=btw+I+use+Arch;Hyprland%2C+but+make+it+Lua;Zero+gaps.+Zero+borders.+Zero+regrets.;Blur+on+everything" />
  <source media="(prefers-color-scheme: light)" srcset="https://readme-typing-svg.herokuapp.com?font=Fira+Code&size=20&pause=1000&color=0969DA&center=true&vCenter=true&width=650&lines=btw+I+use+Arch;Hyprland%2C+but+make+it+Lua;Zero+gaps.+Zero+borders.+Zero+regrets.;Blur+on+everything" />
  <img src="https://readme-typing-svg.herokuapp.com?font=Fira+Code&size=20&pause=1000&color=58A6FF&center=true&vCenter=true&width=650&lines=btw+I+use+Arch;Hyprland%2C+but+make+it+Lua;Zero+gaps.+Zero+borders.+Zero+regrets.;Blur+on+everything" alt="Typing SVG" />
</picture>

<br>

<img src="https://img.shields.io/badge/Arch_Linux-1a1a2e?style=for-the-badge&logo=archlinux&logoColor=1793D1" />
<img src="https://img.shields.io/badge/Hyprland-1a1a2e?style=for-the-badge&logo=hyprland&logoColor=58E1FF" />
<img src="https://img.shields.io/badge/Wayland-1a1a2e?style=for-the-badge&logo=wayland&logoColor=FFBC00" />
<img src="https://img.shields.io/github/last-commit/sawongam/arch-dotfiles?style=for-the-badge&color=1a1a2e&labelColor=2d2d44&label=last+tweak" />

<br><br>

> *"Fast, quiet and blurred. The desktop stays out of the way until you need it."*

</div>

<br>

![desktop](assets/desktop.webp)

<p align="center">
  <img src="assets/tiled.webp" width="49%" alt="tiled windows" />
  <img src="assets/launcher.webp" width="49%" alt="wofi launcher" />
</p>

<br>

## 🧩 The Stack

| | |
|---|---|
| 🐧 **OS** | Arch Linux |
| 🪟 **WM** | [Hyprland](https://hypr.land), configured fully in Lua |
| 📊 **Bar** | [Waybar](https://github.com/Alexays/Waybar), with custom scripts |
| 🚀 **Launcher** | wofi, which also runs clipboard history and the emoji picker |
| 💻 **Terminal** | kitty, *Cherry Midnight* theme, Hack Nerd Font |
| 🔔 **Notifications** | mako, with sounds |
| 🔒 **Lock** | swaylock with a blurred, vignetted screenshot |
| 🖼️ **Wallpaper** | hyprpaper, a random pick for each monitor |
| 🚪 **Login** | greetd + tuigreet |
| 📁 **Files** | Thunar |
| 🌙 **Night light** | wl-gammarelay, gets warmer as the day goes on |

<div align="center">
<img src="https://skillicons.dev/icons?i=arch,linux,bash,lua,py,git&theme=dark" />
</div>

<br>

## 📊 Waybar, but smarter

- 🎵 **Live lyrics**: shows what's playing, and right-click switches to synced lyrics
- 🎙️ **Privacy dots**: mic and camera icons appear **only** while an app is using them
- 🧠 **CPU / RAM**: hover to see which apps are using it all
- 🔋 Battery only shows up while it's draining. Plus network, CPU temperature and volume

## ⚡ Scripts

| | |
|---|---|
| 🎲 `random_wallpaper.sh` | rolls a new wallpaper for each screen (`SUPER + W`) |
| 🌅 `set_blue_light_filter.sh` | 6000K at sunrise, down to 2500K by 22:00 |
| 🪫 `battery_notify.sh` | warns at 30% and again at 15%, run by a systemd timer |
| 🎧 `connect_pods.sh` | `pods` connects your headphones and moves audio to them, `pods off` disconnects |
| 🧹 `cleanup.sh` | safe disk cleanup, with `--dry-run` and `--deep` |
| 📸 `screenshot*.sh` | saves the shot, copies it to the clipboard and sends a notification |

## ⌨️ Keybinds

<details>
<summary><b>Show all keybinds</b> (<code>SUPER</code> is the main key)</summary>
<br>

| Keys | Action |
|---|---|
| `SUPER + Return` | terminal |
| `SUPER + Space` | launcher |
| `SUPER + Q` | close window |
| `SUPER + F` | maximize |
| `SUPER + V` | float / tile |
| `SUPER + h / j / k` | move focus |
| `SUPER + SHIFT + h / j / k / l` | swap windows |
| `SUPER + 1-0` | go to workspace |
| `SUPER + SHIFT + 1-0` | send window to workspace |
| `SUPER + Tab` / `SHIFT + Tab` | next / previous workspace |
| `ALT + Tab` | cycle windows |
| `SUPER + E` or `\` | file manager |
| `SUPER + C` | clipboard history |
| `SUPER + .` | emoji picker |
| `SUPER + P` / `SHIFT + P` | screenshot / screenshot a selection |
| `SUPER + W` | new random wallpaper |
| `SUPER + CTRL + W` / `SHIFT + W` | delete this wallpaper (laptop / external screen) |
| `SUPER + L` | lock |
| `SHIFT + brightness keys` | warmer / cooler screen |
| `SUPER + SHIFT + M` | exit Hyprland |

</details>

## 🗂️ What's inside

```
.config/        hypr · waybar · kitty · mako · wofi · swaylock · Thunar · zed
.scripts/       the scripts above
.wallpapers/    150+ wallpapers
etc/  usr/      system tweaks: greetd · grub · mkinitcpio · udev · tlp · DNS over TLS
packages/       package lists, enabled services, manual installs
sync.sh         copies the live system into this repo
```

## 🛠️ Install

> [!WARNING]
> These configs are set up for **my** laptop: the monitor names (`eDP-1`, `HDMI-A-1`), the grub kernel parameters and the RGB keyboard. Read them before you copy anything.

<details>
<summary><b>Show install steps</b></summary>
<br>

```bash
git clone https://github.com/sawongam/arch-dotfiles.git && cd arch-dotfiles

# packages
sudo pacman -S --needed - < packages/pkglist.txt
yay -S --needed - < packages/aurlist.txt

# configs
cp -r .config .scripts .wallpapers ~/
cp .bashrc .bash_profile .profile ~/
systemctl --user enable --now battery-notify.timer
```

The files in `etc/` and `usr/` go to the same paths under `/`. Pick only the ones you want.
For a full restore from scratch, follow [`packages/manual-installs.md`](packages/manual-installs.md).

</details>

## 🔄 Staying in sync

```bash
./sync.sh --dry-run   # see what changed on the system
./sync.sh             # copy it into the repo
```

It only copies files on its list, removes scripts you deleted on the system, skips `.bak` files and regenerates the package lists. It also runs a **leak check** that warns you about emails, tokens, keys or passwords before anything gets committed. 🔐

<br>

<div align="center">

</div>
