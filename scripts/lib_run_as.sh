#!/usr/bin/env bash

is_user() { [[ $(id -u) -eq $(id -u "$1") ]]; }

run_as_root() {
  if [[ $EUID -eq 0 ]]; then
    "$@"
  elif command -v sudo >/dev/null; then
    sudo "$@"
  else
    su root -c "$(printf '%q ' "$@")"
  fi
}

run_as_user() {
  if is_user "$1"; then
    "${@:2}"
  else
    run_as_root su - "$1" -c "$(printf '%q ' "${@:2}")"
  fi
}
