#!/usr/bin/env bash

# alacritty
tap "open-tap/casks"

# gnu utilities
brew "coreutils"
brew "diffutils"
brew "findutils"
brew "gawk"
brew "gnu-sed"
brew "gnu-tar"
brew "grep"

# system
brew "bash"            # latest shell
brew "ca-certificates" # updated system certificates
brew "gnupg"           # gpg signing keys
brew "openssh"         # ssh tools
brew "openssl"         # updated system certificates
brew "pam-reattach"    # sudo touch id

# basics
brew "btop"    # system monitor
brew "curl"    # file fetcher
brew "fzf"     # scripted fuzzy finding
brew "git"     # version control
brew "htop"    # system monitor
brew "lazygit" # version control
brew "neovim"  # text editor
brew "ripgrep" # quick search
brew "tmux"    # terminal multiplexer

# languages
brew "fnm"      # node version manager
brew "luarocks" # for mason.nvim
brew "node"     # npm for mason.nvim
brew "python"   # pypi for mason.nvim

# ai
brew "opencode"        # coding agent
brew "pi-coding-agent" # coding agent
brew "uv"              # python package installer for mcps

# containers
brew "podman" # container runtime

# fonts
cask "font-code-new-roman-nerd-font"
cask "font-jetbrains-mono-nerd-font"
cask "font-maple-mono-nf"

# ui applications
cask "alt-tab"                                 # alt-tab functionality in macos
cask "google-chrome"                           # browser
cask "karabiner-elements"                      # keyboard overrides
cask "microsoft-auto-update"                   # microsoft products updates provider
cask "microsoft-outlook"                       # work outolook
cask "microsoft-teams"                         # work teams
cask "open-tap/casks/alacritty", trusted: true # terminal emulator
cask "rectangle"                               # window manager
cask "stay"                                    # window manager persistent positions
cask "tunnelblick"                             # work vpn client
cask "utm"                                     # virtual machines

# TO BE DEPRECATED
brew "lima"
brew "qemu"
