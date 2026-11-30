#
# ~/.bashrc
#

# Exit if not running interactively
[[ $- != *i* ]] && return


# ─────────────────────────────────────────────────────────────
# Environment
# ─────────────────────────────────────────────────────────────

export EDITOR="nano"
export VISUAL="$EDITOR"
export REACT_EDITOR="cursor"

# Flutter (managed via fvm)
export PATH="$HOME/development/fvm/default/bin:$PATH"


# Dart / Flutter packages
export PATH="$HOME/.pub-cache/bin:$PATH"

# Antigravity CLI
export PATH="$HOME/.local/bin:$PATH"

# Java
export PATH="/usr/lib/jvm/java-17-openjdk/bin:$PATH"

# Flutter web
export CHROME_EXECUTABLE="/usr/bin/microsoft-edge-stable"


# ─────────────────────────────────────────────────────────────
# Shell
# ─────────────────────────────────────────────────────────────

alias ls='ls --color=auto'
alias grep='grep --color=auto'

PS1='[\u@\h \W]\$ '


# ─────────────────────────────────────────────────────────────
# System
# ─────────────────────────────────────────────────────────────

alias f='poweroff'
# lock first (swaylock daemonizes once the lock is up), then suspend
alias s='swaylock && systemctl suspend'


# ─────────────────────────────────────────────────────────────
# Boot
# ─────────────────────────────────────────────────────────────

alias bootorder='sudo efibootmgr -o 0001,0000,2001,2002,2003'
alias anotherbootorder='sudo efibootmgr -o 0001,0002,2001,2002,2003'


# ─────────────────────────────────────────────────────────────
# Drives
# ─────────────────────────────────────────────────────────────

alias mountc='sudo mount /dev/nvme0n1p2 /mnt/c && thunar /mnt/c'
alias mountd='sudo mount /dev/nvme0n1p3 /mnt/d && thunar /mnt/d'
alias mountusb='sudo mount -o uid=$(id -u),gid=$(id -g) /dev/sda1 /mnt/usb && thunar /mnt/usb'
alias umountusb='sudo umount /dev/sda1 && udisksctl power-off -b /dev/sda'


# ─────────────────────────────────────────────────────────────
# Scripts
# ─────────────────────────────────────────────────────────────

alias pods='$HOME/.scripts/connect_pods.sh'
alias nopods='$HOME/.scripts/connect_pods.sh off'
alias cleanup='$HOME/.scripts/cleanup.sh'
alias bluetemp='$HOME/.scripts/bluelight.sh'
alias blue='blf-start'
alias noblue='blf-stop'

export PATH=~/.npm-global/bin:$PATH

# Keep Go's workspace out of $HOME
export GOPATH="$HOME/development/go"
export GOBIN="$GOPATH/bin"
export PATH="$PATH:$GOBIN"

## [Completion]
## Completion scripts setup. Remove the following line to uninstall
[ -f $HOME/.dart-cli-completion/bash-config.bash ] && . $HOME/.dart-cli-completion/bash-config.bash || true
## [/Completion]

export PATH="$HOME/.shorebird/bin:$PATH"

# >>> droidkit >>>
# Added by droidkit (https://pub.dev/packages/droidkit).
# Remove with: droidkit env --unpersist
export ANDROID_HOME="$HOME/development/android/sdk"
export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"
# <<< droidkit <<<
. "$HOME/.cargo/env"

# blue light filter: stop/start only the temperature loop (wl-gammarelay keeps running)
blf-stop() {
    if pkill -f set_blue_light_filter.sh; then
        echo "blue light loop stopped (wl-gammarelay still running, temp frozen)"
    else
        echo "blue light loop not running"
    fi
}
blf-start() {
    if pgrep -f set_blue_light_filter.sh > /dev/null; then
        echo "already running"
    else
        setsid nohup "$HOME/.scripts/set_blue_light_filter.sh" > /dev/null 2>&1 &
        echo "blue light loop started"
    fi
}
