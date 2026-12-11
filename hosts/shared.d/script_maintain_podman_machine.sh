#!/usr/bin/env bash
set -euo pipefail

_check=0 _force=0
for _arg; do
  case $_arg in
  --check) _check=1 ;;
  -f | --force) _force=1 ;;
  esac
done

_create_machine() { if ! _is_machine_created; then podman machine init --cpus 4 --disk-size 32 --memory 8192; fi; }
_is_machine_created() { podman machine list --format '{{.Name}}' | grep podman-machine-default >/dev/null; }
_start_machine() { { _create_machine || true; } && podman machine start >/dev/null 2>&1 || true; }

_apply_upgrade() { podman machine ssh 'sudo rpm-ostree upgrade' && podman machine restart >/dev/null; }

_preview_upgrade() {
  local _output
  _output=$(podman machine ssh 'sudo rpm-ostree upgrade --check' 2>&1) || {
    printf '%s\n' "$_output"; return 1
  }
  [[ $_output == *'No upgrade available'* ]] || printf '%s\n' "$_output"
}

_step() {
  local _answer _preview
  _preview=$(_preview_upgrade 2>&1)
  [[ -n $_preview ]] || return 0
  if ! ((_force)); then
    printf '%s\n' "$_preview"
    read -rp 'Upgrade Podman machine OS? [Y/n] ' _answer
    [[ -z $_answer || $_answer == [yY]* ]] || return 0
  fi
  _apply_upgrade
}

! podman machine list >/dev/null 2>&1 && exit 1
_start_machine

if ((_check)); then
  _preview=$(_preview_upgrade)
  [[ -z $_preview ]] && exit 0
  printf '%s\n' "$_preview"
  exit 1
fi

_step
