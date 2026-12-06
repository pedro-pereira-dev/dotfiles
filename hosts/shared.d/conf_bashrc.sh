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

if command -v fnm >/dev/null; then eval "$(fnm env --use-on-cd --shell bash)"; fi

_prepend_path \
  "$HOME/.local/bin" \
  "$HOME/.local/share/fnm" \
  /opt/homebrew/bin \
  /opt/homebrew/sbin
unset -f _prepend_path
