#!/usr/bin/env bash

dots_sync() {
  local host
  host=$(select_host "$@") || return 1

  ( # prevents host dots_sync from overriding
    source "$DOTS_ROOT/hosts/$host.sh"
    dots_sync "$@"
    prune_stale_links
  )
}
