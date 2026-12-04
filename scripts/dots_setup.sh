#!/usr/bin/env bash
# shellcheck disable=SC2154

dots_setup() {
  local host

  if ! get_parameter --self "$@" >/dev/null; then
    printf 'Usage: dots setup --self [--host NAME]\n' >&2
    return 2
  fi

  host=$(select_host "$@")

  source "$DOTS_ROOT/hosts/$host.sh"
  "dots_setup_$host" "$@"
}
