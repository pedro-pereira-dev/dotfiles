#!/usr/bin/env bash
# keeps the podman machine created, running and its os upgraded
set -euo pipefail

_check=0 _force=0
for _arg; do
  case $_arg in
  --check) _check=1 ;;
  -f | --force) _force=1 ;;
  esac
done

_confirm() {
  local _answer
  ((_force)) && return
  printf '%s\n' "${@:2}"
  read -rp "$1 Podman machine OS? [Y/n] " _answer
  [[ -z $_answer || $_answer == [yY]* ]]
}

_is_in_sync() { [[ $_updates == *'No updates available'* ]]; }

command -v podman >/dev/null || exit 0

# creates and starts the machine, which --check reports as out of sync
_state=$(podman machine inspect --format '{{.State}}' 2>/dev/null || true)
if [[ $_state != running ]]; then
  ((_check)) && exit 1
  [[ -n $_state ]] || podman machine init --cpus 4 --disk-size 32 --memory 8192
  podman machine start || true
fi
podman system connection default podman-machine-default

# lists available os updates
_updates=$(podman machine ssh 'sudo rpm-ostree upgrade --check' 2>&1 || true)

_is_in_sync && exit
((_check)) && exit 1

# upgrades the os and restarts the machine
if _confirm Upgrade "$_updates"; then
  podman machine ssh 'sudo rpm-ostree upgrade'
  podman machine restart
fi
