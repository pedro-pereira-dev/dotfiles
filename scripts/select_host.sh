#!/usr/bin/env bash
# shellcheck disable=SC2154

select_host() {
  local host

  host=$(get_parameter --host "$@") || true
  if [[ -z $host ]]; then
    host=$(hostname -s)
  fi

  if [[ ! -f $DOTS_ROOT/hosts/$host.sh ]] && command -v fzf >/dev/null; then
    if ! host=$(find "$DOTS_ROOT/hosts" -mindepth 1 -maxdepth 1 -type f -name '*.sh' -exec basename {} .sh \; | fzf); then
      return 1
    fi
  fi

  if [[ ! -f $DOTS_ROOT/hosts/$host.sh ]]; then
    printf '%s - no dotfiles configuration\n' "$host" >&2
    return 1
  fi

  printf '%s\n' "$host"
}
