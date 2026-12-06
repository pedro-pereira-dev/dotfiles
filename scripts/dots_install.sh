#!/usr/bin/env bash

dots_install() {
  local host
  host=$(select_host "$@") || return 1
  source "$DOTS_ROOT/hosts/$host.sh"

  dots_setup
  dots_update
  "$DOTFILES_WORKSPACE/dots" sync --host "$host"
}
