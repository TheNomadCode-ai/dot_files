# ==========================================================
# Enhanced ZSH Configuration
# ==========================================================


# ==========================================================
# Colors
# ==========================================================

autoload -U colors && colors
export TERM=xterm-256color


# ==========================================================
# History
# ==========================================================

HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000

setopt APPEND_HISTORY
setopt INC_APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_SAVE_NO_DUPS
setopt HIST_REDUCE_BLANKS


# ==========================================================
# Completion
# ==========================================================

autoload -Uz compinit

_zcompdump="${ZDOTDIR:-$HOME}/.zcompdump"

if [[ -n ${_zcompdump}(#qN.mh+24) ]]; then
    compinit
else
    compinit -C
fi

unset _zcompdump

setopt AUTO_CD
setopt AUTO_PUSHD
setopt CORRECT
setopt COMPLETE_IN_WORD

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'


# ==========================================================
# Keybindings
# ==========================================================

bindkey -e

# Ctrl + Left / Right
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word

# Alternative sequences
bindkey '^[[5C' forward-word
bindkey '^[[5D' backward-word

# Home / End
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line

# History search
bindkey '^P' up-history
bindkey '^N' down-history

# Search history based on what has already been typed
autoload -Uz up-line-or-beginning-search
autoload -Uz down-line-or-beginning-search

zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search

bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search


# ==========================================================
# Git Integration
# ==========================================================

autoload -Uz vcs_info

zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' check-for-changes true
zstyle ':vcs_info:git:*' unstagedstr '*'
zstyle ':vcs_info:git:*' stagedstr '*'
zstyle ':vcs_info:git:*' formats '%b%c%u'
zstyle ':vcs_info:git:*' actionformats '%b|%a%c%u'


# ==========================================================
# Prompt / Command Timer
# ==========================================================

setopt PROMPT_SUBST

typeset -g CMD_START_TIME=0
typeset -g CMD_TIME=0

preexec() {
    CMD_START_TIME=$SECONDS
}

precmd() {
    if (( CMD_START_TIME )); then
        CMD_TIME=$(( SECONDS - CMD_START_TIME ))
    else
        CMD_TIME=0
    fi

    CMD_START_TIME=0

    vcs_info

    print -Pn "\e]0;%n@%m - %~\a"
}

PROMPT='
%F{cyan}╭─%f %F{green}[%n@%m]%f %F{blue}[%~]%f %F{yellow}[%D{%H:%M}]%f %F{magenta}[${vcs_info_msg_0_}]%f
%F{cyan}╰─%f '

RPROMPT='%F{cyan}⏱ ${CMD_TIME}s%f'


# ==========================================================
# Aliases
# ==========================================================

# ----------------------------------------------------------
# Navigation
# ----------------------------------------------------------

alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'


# ----------------------------------------------------------
# Listing
# ----------------------------------------------------------

if command -v eza >/dev/null 2>&1; then

    alias ls='eza --color=always --icons'
    alias la='ls -al'
    alias ll='ls -l'
    alias lt='ls --tree'
    alias ll.='ls -d .*'

else

    alias la='ls -Alh'
    alias ll='ls -lh'
    alias ll.='ls -d .* -lh'

fi


# ----------------------------------------------------------
# File Safety
# ----------------------------------------------------------

alias cp='cp -iv'
alias mv='mv -iv'
alias rm='rm -i'
alias mkdir='mkdir -pv'


# ----------------------------------------------------------
# Disk
# ----------------------------------------------------------

alias df='df -h'
alias du='du -h'


# ----------------------------------------------------------
# Find
# ----------------------------------------------------------

alias ff='find . -type f -name'
alias fd='find . -type d -name'


# ----------------------------------------------------------
# Git
# ----------------------------------------------------------

alias gs='git status'
alias ga='git add'
alias gaa='git add .'
alias gc='git commit -m'
alias gb='git branch'
alias gcb='git checkout -b'
alias gp='git push'
alias gpull='git pull'
alias gl='git log --oneline --graph --decorate'


# ----------------------------------------------------------
# Network
# ----------------------------------------------------------

alias ports='sudo lsof -i -P -n | grep LISTEN'
alias netinfo='ip addr show'


# ----------------------------------------------------------
# Fastfetch
# ----------------------------------------------------------

if command -v fastfetch >/dev/null 2>&1; then
    alias ffetch='fastfetch --logo none'
fi


# ----------------------------------------------------------
# Useful
# ----------------------------------------------------------

alias please='sudo'


# ==========================================================
# Automatic Directory Listing
# ==========================================================

chpwd() {
    ls
}


# ==========================================================
# MKCD
# ==========================================================

mkcd() {

    if [[ -z "$1" ]]; then
        echo "Usage: mkcd <directory>"
        return 1
    fi

    mkdir -p "$1" && cd "$1"
}


# ==========================================================
# Archive Extraction
# ==========================================================

extract() {

    if [[ -z "$1" ]]; then
        echo "Usage: extract <archive>"
        return 1
    fi

    if [[ ! -f "$1" ]]; then
        echo "File not found: $1"
        return 1
    fi

    case "$1" in

        *.tar.gz|*.tgz)
            tar -xzf "$1"
            ;;

        *.tar.bz2|*.tbz2)
            tar -xjf "$1"
            ;;

        *.tar.xz|*.txz)
            tar -xJf "$1"
            ;;

        *.tar)
            tar -xf "$1"
            ;;

        *.zip)
            unzip "$1"
            ;;

        *.7z)
            7z x "$1"
            ;;

        *.rar)
            unrar x "$1"
            ;;

        *.gz)
            gunzip "$1"
            ;;

        *.bz2)
            bunzip2 "$1"
            ;;

        *.xz)
            unxz "$1"
            ;;

        *)
            echo "Unsupported archive format: $1"
            return 1
            ;;

    esac
}


# ==========================================================
# Detect Distribution
# ==========================================================

typeset -g DISTRO="Unknown"
typeset -g PKG_MANAGER="Unknown"

if [[ -f /etc/os-release ]]; then

    source /etc/os-release

    DISTRO="${PRETTY_NAME:-${NAME:-Unknown}}"

fi


# ==========================================================
# Detect Package Manager
# ==========================================================

detect_package_manager() {

    # Arch / Arch-based
    if command -v pacman >/dev/null 2>&1; then
        PKG_MANAGER="pacman"

    # Fedora / RHEL / Rocky / Alma
    elif command -v dnf >/dev/null 2>&1; then
        PKG_MANAGER="dnf"

    # Older Fedora / RHEL
    elif command -v yum >/dev/null 2>&1; then
        PKG_MANAGER="yum"

    # Debian / Ubuntu / Mint / Pop!_OS
    elif command -v apt >/dev/null 2>&1; then
        PKG_MANAGER="apt"

    # openSUSE
    elif command -v zypper >/dev/null 2>&1; then
        PKG_MANAGER="zypper"

    # Alpine
    elif command -v apk >/dev/null 2>&1; then
        PKG_MANAGER="apk"

    # Void Linux
    elif command -v xbps-install >/dev/null 2>&1; then
        PKG_MANAGER="xbps"

    # Gentoo
    elif command -v emerge >/dev/null 2>&1; then
        PKG_MANAGER="emerge"

    # Nix
    elif command -v nix-env >/dev/null 2>&1; then
        PKG_MANAGER="nix"

    fi
}

detect_package_manager


# ==========================================================
# Package Manager Functions
# ==========================================================

pkg_update() {

    case "$PKG_MANAGER" in

        pacman)
            sudo pacman -Syu
            ;;

        apt)
            sudo apt update && sudo apt upgrade
            ;;

        dnf)
            sudo dnf upgrade --refresh
            ;;

        yum)
            sudo yum update
            ;;

        zypper)
            sudo zypper refresh
            sudo zypper update
            ;;

        apk)
            sudo apk update
            sudo apk upgrade
            ;;

        xbps)
            sudo xbps-install -Su
            ;;

        emerge)
            sudo emerge --sync
            sudo emerge --update --deep --newuse @world
            ;;

        nix)
            nix-channel --update
            ;;

        *)
            echo "Unsupported package manager: $PKG_MANAGER"
            return 1
            ;;

    esac
}


pkg_install() {

    if [[ -z "$*" ]]; then
        echo "Usage: install <package>"
        return 1
    fi

    case "$PKG_MANAGER" in

        pacman)
            sudo pacman -S "$@"
            ;;

        apt)
            sudo apt install "$@"
            ;;

        dnf)
            sudo dnf install "$@"
            ;;

        yum)
            sudo yum install "$@"
            ;;

        zypper)
            sudo zypper install "$@"
            ;;

        apk)
            sudo apk add "$@"
            ;;

        xbps)
            sudo xbps-install "$@"
            ;;

        emerge)
            sudo emerge "$@"
            ;;

        nix)
            nix-env -iA "$@"
            ;;

        *)
            echo "Unsupported package manager: $PKG_MANAGER"
            return 1
            ;;

    esac
}


pkg_remove() {

    if [[ -z "$*" ]]; then
        echo "Usage: remove <package>"
        return 1
    fi

    case "$PKG_MANAGER" in

        pacman)
            sudo pacman -Rns "$@"
            ;;

        apt)
            sudo apt remove "$@"
            ;;

        dnf)
            sudo dnf remove "$@"
            ;;

        yum)
            sudo yum remove "$@"
            ;;

        zypper)
            sudo zypper remove "$@"
            ;;

        apk)
            sudo apk del "$@"
            ;;

        xbps)
            sudo xbps-remove "$@"
            ;;

        emerge)
            sudo emerge --unmerge "$@"
            ;;

        nix)
            nix-env --uninstall "$@"
            ;;

        *)
            echo "Unsupported package manager: $PKG_MANAGER"
            return 1
            ;;

    esac
}


pkg_search() {

    if [[ -z "$*" ]]; then
        echo "Usage: search <package>"
        return 1
    fi

    case "$PKG_MANAGER" in

        pacman)
            pacman -Ss "$@"
            ;;

        apt)
            apt search "$@"
            ;;

        dnf)
            dnf search "$@"
            ;;

        yum)
            yum search "$@"
            ;;

        zypper)
            zypper search "$@"
            ;;

        apk)
            apk search "$@"
            ;;

        xbps)
            xbps-query -Rs "$@"
            ;;

        emerge)
            emerge --search "$@"
            ;;

        nix)
            nix search nixpkgs "$@"
            ;;

        *)
            echo "Unsupported package manager: $PKG_MANAGER"
            return 1
            ;;

    esac
}


pkg_info() {

    if [[ -z "$*" ]]; then
        echo "Usage: info <package>"
        return 1
    fi

    case "$PKG_MANAGER" in

        pacman)
            pacman -Si "$@"
            ;;

        apt)
            apt show "$@"
            ;;

        dnf)
            dnf info "$@"
            ;;

        yum)
            yum info "$@"
            ;;

        zypper)
            zypper info "$@"
            ;;

        apk)
            apk info "$@"
            ;;

        xbps)
            xbps-query -S "$@"
            ;;

        emerge)
            emerge --info "$@"
            ;;

        nix)
            nix search nixpkgs "$@"
            ;;

        *)
            echo "Unsupported package manager: $PKG_MANAGER"
            return 1
            ;;

    esac
}


# ==========================================================
# Friendly Package Commands
# ==========================================================

alias update='pkg_update'
alias install='pkg_install'
alias remove='pkg_remove'
alias search='pkg_search'
alias pinfo='pkg_info'


# ==========================================================
# Package Manager Information
# ==========================================================

pkg() {

    echo
    print -P "%F{cyan}Package Manager Information%f"
    print -P "--------------------------------"
    print -P "%F{yellow}Distribution:%f $DISTRO"
    print -P "%F{yellow}Package Manager:%f $PKG_MANAGER"
    echo

    case "$PKG_MANAGER" in

        pacman)
            pacman --version | head -1
            ;;

        apt)
            apt --version | head -1
            ;;

        dnf)
            dnf --version | head -1
            ;;

        yum)
            yum --version | head -1
            ;;

        zypper)
            zypper --version | head -1
            ;;

        apk)
            apk --version | head -1
            ;;

        xbps)
            xbps-install --version | head -1
            ;;

        emerge)
            emerge --version | head -1
            ;;

        nix)
            nix --version
            ;;

        *)
            echo "No supported package manager detected."
            ;;

    esac
}


# ==========================================================
# Zoxide
# ==========================================================

if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init zsh)"
fi


# ==========================================================
# FZF
# ==========================================================

if command -v fzf >/dev/null 2>&1; then
    eval "$(fzf --zsh)"
fi


# ==========================================================
# Fetch System Information
# ==========================================================

if command -v fastfetch >/dev/null 2>&1; then

    fetchit() {
        fastfetch \
            --logo none \
            --structure \
            OS:Kernel:Uptime:CPU:GPU:Memory:Disk
    }

else

    fetchit() {

        echo "SYSTEM INFORMATION"
        echo "=================="

        if [[ -f /etc/os-release ]]; then
            grep PRETTY_NAME /etc/os-release
        fi

        echo "Kernel: $(uname -r)"
        echo "Uptime: $(uptime -p)"

        if command -v lscpu >/dev/null 2>&1; then
            lscpu | grep "Model name" | head -1
        fi

        if command -v lspci >/dev/null 2>&1; then
            lspci | grep -Ei 'vga|3d|display'
        fi

        echo
        free -h

        echo
        df -h /

    }

fi


# ==========================================================
# Command Not Found
# ==========================================================

# Arch / pkgfile
if [[ -r /usr/share/doc/pkgfile/command-not-found.zsh ]]; then
    source /usr/share/doc/pkgfile/command-not-found.zsh
fi

# Debian / Ubuntu
if [[ -r /etc/zsh_command_not_found ]]; then
    source /etc/zsh_command_not_found
fi


# ==========================================================
# Colored Cheatsheet
# ==========================================================

cheat() {

    print -P "%F{cyan}====================================%f"
    print -P "%F{green}             CHEATSHEET             %f"
    print -P "%F{cyan}====================================%f"

    print

    print -P "%F{yellow}Navigation%f"
    print -P "  %F{green}..%f       parent directory"
    print -P "  %F{green}...%f      two levels up"
    print -P "  %F{green}....%f     three levels up"
    print -P "  %F{green}z%f        smart directory jump"

    print

    print -P "%F{yellow}Files%f"
    print -P "  %F{green}la%f       list all"
    print -P "  %F{green}ll%f       long list"
    print -P "  %F{green}lt%f       tree view"
    print -P "  %F{green}ll.%f      hidden files"
    print -P "  %F{green}extract%f  extract archive"

    print

    print -P "%F{yellow}Packages%f"
    print -P "  %F{green}pkg%f       package manager info"
    print -P "  %F{green}update%f    update system"
    print -P "  %F{green}install%f   install package"
    print -P "  %F{green}remove%f    remove package"
    print -P "  %F{green}search%f    search package"
    print -P "  %F{green}pinfo%f     package information"

    print

    print -P "%F{yellow}Git%f"
    print -P "  %F{green}gs%f       status"
    print -P "  %F{green}gaa%f      add all"
    print -P "  %F{green}gc%f       commit"
    print -P "  %F{green}gb%f       branch"
    print -P "  %F{green}gcb%f      checkout -b"
    print -P "  %F{green}gp%f       push"
    print -P "  %F{green}gpull%f    pull"
    print -P "  %F{green}gl%f       graph log"

    print

    print -P "%F{yellow}System%f"
    print -P "  %F{green}fetchit%f   system information"
    print -P "  %F{green}ports%f     open ports"
    print -P "  %F{green}netinfo%f   network information"

    print

    print -P "%F{yellow}Utilities%f"
    print -P "  %F{green}mkcd%f      create + enter directory"
    print -P "  %F{green}please%f    sudo"

    print

    print -P "%F{cyan}====================================%f"
}


# ==========================================================
# Colored Man Pages
# ==========================================================

export LESS='-R'

export LESS_TERMCAP_mb=$'\e[1;31m'
export LESS_TERMCAP_md=$'\e[1;36m'
export LESS_TERMCAP_me=$'\e[0m'
export LESS_TERMCAP_se=$'\e[0m'
export LESS_TERMCAP_so=$'\e[1;33m'
export LESS_TERMCAP_ue=$'\e[0m'
export LESS_TERMCAP_us=$'\e[1;32m'

export MANPAGER="less -R"


# ==========================================================
# ZSH Plugins
# ==========================================================

# Autosuggestions

_zsh_autosuggestions="/usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh"

if [[ -f "$_zsh_autosuggestions" ]]; then
    source "$_zsh_autosuggestions"
fi


# Syntax highlighting
# MUST be loaded last

_zsh_syntax_highlighting="/usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

if [[ -f "$_zsh_syntax_highlighting" ]]; then
    source "$_zsh_syntax_highlighting"
fi

unset _zsh_autosuggestions
unset _zsh_syntax_highlighting


# ==========================================================
# Startup
# ==========================================================

if [[ $- == *i* ]]; then

    # System information
    fetchit

    echo

fi