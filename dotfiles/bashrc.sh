#!/usr/bin/env bash

export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8

_prepend_path() { if [[ -d $1 && ":$PATH:" != *":$1:"* ]]; then export PATH="$1:$PATH"; fi; }
_prepend_path /opt/homebrew/sbin
_prepend_path /opt/homebrew/bin
_prepend_path "$HOME/.local/bin"

# bash completion
if [[ -r /opt/homebrew/etc/profile.d/bash_completion.sh ]]; then
  source /opt/homebrew/etc/profile.d/bash_completion.sh
fi

# fnm
_prepend_path "$HOME/.local/share/fnm"
if command -v fnm >/dev/null; then
  eval "$(fnm env --use-on-cd --shell bash)"
fi

# opencode
_prepend_path "$HOME/.opencode/bin"

# vue
export VUE_TS_PLUGIN=/opt/homebrew/opt/vue-language-server/libexec/lib/node_modules/@vue/language-server/node_modules/@vue/typescript-plugin

unset -f _prepend_path
