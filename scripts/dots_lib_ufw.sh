#!/usr/bin/env bash

apply_ufw_rules() {
  local _file _line
  run_as_root ufw --force reset >/dev/null
  for _file in /etc/ufw/dots/*; do
    [[ -f $_file ]] || continue
    while IFS= read -r _line; do
      [[ -z $_line || $_line == '#'* ]] && continue
      # shellcheck disable=SC2086
      run_as_root ufw $_line
    done <"$_file"
  done
  run_as_root ufw --force enable
}
