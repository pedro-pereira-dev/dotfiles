#!/usr/bin/env bash
# shellcheck disable=SC2086

ufw_state_file=/etc/ufw/dots.state

ufw_current_state() {
  cat /etc/ufw/dots/* 2>/dev/null
  run_as_root ufw status | head -n 1
  run_as_root ufw show added
}

apply_ufw_rules() {
  local _line _state
  _state=$(ufw_current_state | sha256sum)
  [[ $(run_as_root cat "$ufw_state_file" 2>/dev/null) == "$_state" ]] && return 0
  run_as_root ufw --force reset >/dev/null
  while IFS= read -r _line; do
    [[ -z $_line || $_line == '#'* ]] && continue
    run_as_root ufw $_line
  done < <(cat /etc/ufw/dots/* 2>/dev/null)
  run_as_root ufw --force enable
  ufw_current_state | sha256sum | run_as_root tee "$ufw_state_file" >/dev/null
}
