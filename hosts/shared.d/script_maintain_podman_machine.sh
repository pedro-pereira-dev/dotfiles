#!/usr/bin/env bash
set -euo pipefail

_check=0 _force=0
for _arg; do
  case $_arg in
  --check) _check=1 ;;
  -f | --force) _force=1 ;;
  *) printf 'unknown argument: %s\n' "$_arg" >&2; exit 2 ;;
  esac
done

_ensure_machine() {
  podman machine list --format '{{.Name}}' | grep -qx 'podman-machine-default\*\?' ||
    podman machine init --cpus 4 --disk-size 32 --memory 8192
  podman machine start >/dev/null 2>&1 || true
}

_preview_upgrade() {
  local _output
  _output=$(podman machine ssh 'sudo rpm-ostree upgrade --check' 2>&1) || { printf '%s\n' "$_output"; return 1; }
  [[ $_output == *'No upgrade available'* ]] || printf '%s\n' "$_output"
}

podman machine list >/dev/null 2>&1 || exit 1
_ensure_machine

_preview=$(_preview_upgrade) || { printf '%s\n' "$_preview" >&2; exit 1; }
[[ -z $_preview ]] && exit 0
printf '%s\n' "$_preview"
((_check)) && exit 1

if ! ((_force)); then
  read -rp 'Upgrade Podman machine OS? [Y/n] ' _answer
  [[ -z $_answer || $_answer == [yY]* ]] || exit 0
fi
podman machine ssh 'sudo rpm-ostree upgrade' && podman machine restart >/dev/null
