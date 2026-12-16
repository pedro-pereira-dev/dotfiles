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
    [[ -d $entry && $result != *":$entry:"* ]] && result+="$entry:"
  done
  result=${result#:}
  export PATH=${result%:}
}
