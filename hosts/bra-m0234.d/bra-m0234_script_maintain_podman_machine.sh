#!/usr/bin/env bash
set -euo pipefail

_check=0 _force=0
for _arg; do
  case $_arg in
  --check) _check=1 ;;
  -f | --force) _force=1 ;;
  esac
done

podman machine list --format '{{.Name}}' | grep -q . || podman machine init --cpus 4 --disk-size 32 --memory 8192
podman system connection default podman-machine-default
podman machine inspect --format '{{.State}}' | grep -qx running || podman machine start || true

_is_in_sync() { [[ $_updates == *'No updates available'* ]]; }
_updates=$(podman machine ssh 'sudo rpm-ostree upgrade --check' 2>&1 || true)

_apply_upgrade() { podman machine ssh 'sudo rpm-ostree upgrade' && podman machine restart; }

_preview_upgrade() { printf '%s\n' "$_updates"; }

_step() {
  local _action=$3 _subject=$2 _verb=$1
  local _answer _preview
  _preview=$("_preview_$_action" 2>&1)
  [[ -n $_preview ]] || return 0
  if ! ((_force)); then
    printf '%s\n' "$_preview"
    read -rp "$_verb $_subject? [Y/n] " _answer
    [[ -z $_answer || $_answer == [yY]* ]] || return 0
  fi
  "_apply_$_action"
}

_is_in_sync && exit
((_check)) && exit 1

_step 'Upgrade' 'Podman machine OS' upgrade
