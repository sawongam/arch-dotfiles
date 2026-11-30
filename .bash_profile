#
# ~/.bash_profile
#

[[ -f ~/.bashrc ]] && . ~/.bashrc

## [Completion]
## Completion scripts setup. Remove the following line to uninstall
[ -f $HOME/.dart-cli-completion/bash-config.bash ] && . $HOME/.dart-cli-completion/bash-config.bash || true
## [/Completion]



# Added by Antigravity CLI installer
export PATH="$HOME/.local/bin:$PATH"
. "$HOME/.cargo/env"
