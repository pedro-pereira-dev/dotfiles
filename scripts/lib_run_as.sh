#!/usr/bin/env bash

is_root() { [[ $(id -u) -eq 0 ]]; }
is_user() { [[ $(id -u) -eq $(id -u "$1") ]]; }

run_as_root() {
  if is_root; then
    "$@"
  elif command -v doas >/dev/null; then
    doas "$@"
  elif command -v sudo >/dev/null; then
    sudo "$@"
  else
    su root -c "$(printf '%q ' "$@")"
  fi
}

run_as_user() {
  local _user=$1
  shift
  if is_user "$_user"; then
    "$@"
  else
    run_as_root su - "$_user" -c "$(printf '%q ' "$@")"
  fi
}
