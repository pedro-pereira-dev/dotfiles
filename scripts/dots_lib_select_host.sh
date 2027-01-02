#!/usr/bin/env bash

# prints the value of a flag given as --flag value or --flag=value
# fails when the value is missing or looks like another flag
_get_parameter() {
  local _arg _flag=$1 _next=0
  shift
  for _arg; do
    if ((_next)); then
      if [[ $_arg == -* ]]; then return 1; fi
      printf '%s\n' "$_arg" && return 0
    fi
    case $_arg in
    "$_flag") _next=1 ;;
    "$_flag="*) printf '%s\n' "${_arg#*=}" && return 0 ;;
    esac
  done
  return 1
}

# resolves the host from --host
# resolves to the system's hostname, if not provided
# otherwise, prompts the user confirmation with fzf options
# fails unless a matching host file exists
select_host() {
  local _host

  _host=$(_get_parameter --host "$@") || true
  if [[ -z $_host ]]; then _host=$(hostname -s 2>/dev/null) || true; fi
  if [[ ! -f $DOTS_ROOT/hosts/$_host.sh ]] && command -v fzf >/dev/null; then
    if ! _host=$(find "$DOTS_ROOT/hosts" -mindepth 1 -maxdepth 1 -type f -name '*.sh' -exec basename {} .sh \; | fzf); then
      return 1
    fi
  fi

  if [[ -z $_host ]] && ! command -v fzf >/dev/null; then
    printf 'unable to determine host: hostname failed and fzf not found, use --host\n' >&2
    return 1
  fi

  if [[ ! -f $DOTS_ROOT/hosts/$_host.sh ]]; then
    printf '%s - no dotfiles configuration\n' "$_host" >&2
    return 1
  fi

  printf '%s\n' "$_host"
}
