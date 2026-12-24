# ~/.bashrc: executed by bash(1) for non-login shells.

# If not running interactively, don't do anything
case $- in
*i*) ;;
*) return ;;
esac

# don't put duplicate lines or lines starting with space in the history.
# See bash(1) for more options
HISTCONTROL=ignoreboth

# append to the history file, don't overwrite it
shopt -s histappend

# Unrestricted history
HISTSIZE=
HISTFILESIZE=

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# set variable identifying the chroot you work in (used in the prompt below)
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
    debian_chroot=$(cat /etc/debian_chroot)
fi

# set a fancy prompt (non-color, unless we know we "want" color)
case "$TERM" in
xterm-color | *-256color) color_prompt=yes ;;
esac

# uncomment for a colored prompt, if the terminal has the capability; turned
# off by default to not distract the user: the focus in a terminal window
# should be on the output of commands, not on the prompt
#force_color_prompt=yes

if [ -n "$force_color_prompt" ]; then
    if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
        # We have color support; assume it's compliant with Ecma-48
        # (ISO/IEC-6429). (Lack of such support is extremely rare, and such
        # a case would tend to support setf rather than setaf.)
        color_prompt=yes
    else
        color_prompt=
    fi
fi

if [ "$color_prompt" = yes ]; then
    # PS1='${debian_chroot:+($debian_chroot)}\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '
    PS1='${debian_chroot:+($debian_chroot)}\[\033[1;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '
else
    PS1='${debian_chroot:+($debian_chroot)}\u@\h:\w\$ '
fi
unset color_prompt force_color_prompt

# If this is an xterm set the title to user@host:dir
case "$TERM" in
xterm* | rxvt*)
    PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
    ;;
*) ;;
esac

# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if ! shopt -oq posix; then
    if [ -f /usr/share/bash-completion/bash_completion ]; then
        . /usr/share/bash-completion/bash_completion
    elif [ -f /etc/bash_completion ]; then
        . /etc/bash_completion
    fi
fi

if [ -d "$HOME/.local/bin" ]; then
    PATH="$HOME/.local/bin:$PATH"
fi

if [ -f /tmp/.notmux ]; then
    export NOTMUX=true
    rm /tmp/.notmux
fi

# Functions

# Resizes the current window to
# $1 - width
# $2 - height
resize_current_window() {
    wmctrl -r :ACTIVE: -e 0,$(xdotool getwindowgeometry $(xdotool getactivewindow) | grep "Position" | awk '{print $2}'),$1,$2
}

# enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto'
    #alias dir='dir --color=auto'
    #alias vdir='vdir --color=auto'

    alias grep='grep --color=auto'
    #alias fgrep='fgrep --color=auto'
    #alias egrep='egrep --color=auto'
fi

# colored GCC warnings and errors
#export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

# some more ls aliases
#alias ll='ls -l'
#alias la='ls -A'
#alias l='ls -CF'

# Alias definitions.
# You may want to put all your additions into a separate file like
# ~/.bash_aliases, instead of adding them here directly.
# See /usr/share/doc/bash-doc/examples in the bash-doc package.
if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi

alias lynx='lynx -vikeys'
# alias tmux="tmux -2"
alias xt132x43="resize_current_window 1330,860"
alias xt80x43="resize_current_window 804,860"
alias xt80x24="resize_current_window 804,504"
##alias gitls-m='git diff --name-only origin/$(git branch --show-current)'
alias tmuxt2='tmux -L syed-f2 -f ~/.config/tmux/tmux.2.conf'
alias nvi='NVIM_MINIMAL=1 nvim'
alias svim='EDITOR="env NVIM_MINIMAL=1 $HOME/.local/bin/nvim" sudoedit'
##alias yarn='yarn --use-yarnrc ~/.config/yarn/config'
alias xcopy='xclip -selection clipboard'
alias codex='codex --no-daemon'

#export VIMINIT='let $MYVIMRC="~/.config/vim/vimrc" | source $MYVIMRC'
# Keep LightDM's authority path. A runtime file is only used if it exists.
if [[ -z ${XAUTHORITY:-} && -n ${XDG_RUNTIME_DIR:-} && -r $XDG_RUNTIME_DIR/Xauthority ]]; then
    export XAUTHORITY="$XDG_RUNTIME_DIR/Xauthority"
fi
##export GRADLE_USER_HOME=~/.local/share/gradle
##export FLYCTL_INSTALL="/home/syed-f/.fly"
##export PATH="$FLYCTL_INSTALL/bin:$PATH"

uxterm_color_scheme() {
    local hours
    hours=$(date +%H)
    is_hour_dark() {
        [ "$hours" -gt 17 ] || [ "$hours" -lt 6 ]
    }
    if { [ ! -f /tmp/.colormode_ran_dark ] && is_hour_dark; } ||
        { [ ! -f /tmp/.colormode_ran_light ] && ! is_hour_dark; }; then
        uxterm-setcolor "$hours"
    fi
}

# XTerm only (XTERM_VERSION is set by XTerm and inherited by the tmux it
# starts); Alacritty's colours come from theme-switch
[ -n "$XTERM_VERSION" ] && uxterm_color_scheme
case $- in *i*)
    # Muffin 6.6.3 doesn't focus new Alacritty (winit) windows on X11
    # (linuxmint/muffin#772, fixed upstream after 6.6.3): have the window's
    # first shell activate it. Outside tmux only, so tmux panes (which may
    # inherit another window's ALACRITTY_WINDOW_ID) never steal focus.
    # TODO: remove once Debian ships a muffin newer than 6.6.3 with the fix
    # (check: `dpkg-query -W muffin`, then launch Alacritty without this).
    [ -n "$ALACRITTY_WINDOW_ID" ] && [ -z "$TMUX" ] && command -v xdotool >/dev/null &&
        xdotool windowactivate "$ALACRITTY_WINDOW_ID" 2>/dev/null
    [ "$NOTMUX" != "true" ] && [ "$TERM_PROGRAM" != "vscode" ] && { [ "$TERM" == "xterm-256color" ] || [ "$TERM" == "alacritty" ]; } && [ -z "$TMUX" ] && exec tmux
    ;;
esac

set -o vi

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"                   # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion" # This loads nvm bash_completion

# Set up fzf key bindings and fuzzy completion
eval "$(fzf --bash)"
eval "$(starship init bash)"

# pnpm
export PNPM_HOME="/home/syedf/.local/share/pnpm"
case ":$PATH:" in
*":$PNPM_HOME:"*) ;;
*) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end

# golang (manually installed)
#export PATH=$PATH:/usr/local/go/bin
# go: module cache and sources under XDG data, `go install` into ~/.local/bin
export GOPATH="${XDG_DATA_HOME:-$HOME/.local/share}/go"
export GOBIN="$HOME/.local/bin"

# cargo/rust
export CARGO_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/cargo"
export CARGO_INSTALL_ROOT="$HOME/.local"
