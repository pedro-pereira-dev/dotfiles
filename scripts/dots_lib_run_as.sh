#!/usr/bin/env bash

# compares if executed uid equals the argument username
is_user() { [[ $(id -u) -eq $(id -u "$1") ]]; }

# runs command as root with the available methods
run_as_root() {
  if [[ $EUID -eq 0 ]]; then
    "$@"
  elif command -v sudo >/dev/null; then
    sudo "$@"
  else
    su root -c "$(printf '%q ' "$@")"
  fi
}

# runs command as user in order to keep the correct file permissions
run_as_user() {
  if is_user "$1"; then
    "${@:2}"
  else
    run_as_root su - "$1" -c "$(printf '%q ' "${@:2}")"
  fi
}
