#!/usr/bin/env bash

# sources utils functions
for _script in "$HOME"/.bashrc.d/*.sh; do source "$_script"; done
# updates PATH
_prepend_path \
  "$HOME/.local/bin" \
  /opt/homebrew/bin \
  /opt/homebrew/sbin \
  /opt/homebrew/opt/coreutils/libexec/gnubin \
  /opt/homebrew/opt/diffutils/libexec/gnubin \
  /opt/homebrew/opt/findutils/libexec/gnubin \
  /opt/homebrew/opt/gawk/libexec/gnubin \
  /opt/homebrew/opt/gnu-sed/libexec/gnubin \
  /opt/homebrew/opt/gnu-tar/libexec/gnubin \
  /opt/homebrew/opt/grep/libexec/gnubin
# sets bash prompt
PROMPT_COMMAND='_set_prompt'
