#!/usr/bin/env bash

_prepend_path() {
  local entry pending='' result=':'
  # joins paths
  for entry in "$@"; do
    [[ -d $entry ]] && pending+="$entry:"
  done
  pending+=${PATH+"$PATH:"}
  [[ -n $pending ]] || return 0
  # appends paths and removes duplicates
  while [[ -n $pending ]]; do
    entry=${pending%%:*}
    pending=${pending#*:}
    [[ $result == *":$entry:"* ]] || result+="$entry:"
  done
  result=${result#:}
  export PATH=${result%:}
}

if command -v mise >/dev/null; then eval "$(mise activate bash)"; fi

_prepend_path \
  "$HOME/.local/bin" \
  /opt/homebrew/bin \
  /opt/homebrew/sbin
unset -f _prepend_path
