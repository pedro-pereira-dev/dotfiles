#!/usr/bin/env bash

dots_sync() {
  local host
  host=$(select_host "$@") || return 1

  (
    source "$DOTS_ROOT/hosts/$host.sh"
    dots_sync "$@"
  )
}
