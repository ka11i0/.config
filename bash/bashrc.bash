# .bashrc

# Source global definitions
if [ -f /etc/bashrc ]; then
    . /etc/bashrc
fi

# User specific environment
if ! [[ "$PATH" =~ "$HOME/.local/bin:$HOME/bin:" ]]; then
    PATH="$HOME/.local/bin:$HOME/bin:$PATH"
fi

# Shell tools
if ! [[ "$PATH" =~ "$HOME/.config/shell-tools" ]]; then
    PATH="$HOME/.config/shell-tools:$PATH"
fi
export PATH

# User specific aliases and functions
. "$HOME/.cargo/env"

# Add aliases
if [ -f "$HOME/.config/bash/aliases.bash" ]; then
    . "$HOME/.config/bash/aliases.bash"
fi

# Prompt customization
. git-prompt.sh
PS1='\[\e[0;36m\]\w\[\e[0;33m\]$(__git_ps1 " (%s)")\[\e[0m\]\n\$ '
