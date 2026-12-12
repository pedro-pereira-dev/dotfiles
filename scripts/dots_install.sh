#!/usr/bin/env bash

dots_install() {
  local _host
  _host=$(select_host "$@") || return 1

  source "$DOTS_ROOT/hosts/$_host.sh"
  dots_setup
  dots_update
  "$DOTFILES_WORKSPACE/dots" sync --host "$_host"
}
