#!/usr/bin/env bash
# keeps macos up to date with software updates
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
  read -rp "$1 macOS updates? [Y/n] " _answer
  [[ -z $_answer || $_answer == [yY]* ]]
}

_is_in_sync() { [[ $_updates == *'No new software available'* ]]; }

command -v softwareupdate >/dev/null || exit 0

# lists available updates
_updates=$(softwareupdate --list 2>&1)

_is_in_sync && exit
((_check)) && exit 1

# installs updates, previewing their labels when found
_labels=$(sed -n 's/^\* Label: //p' <<<"$_updates")
if _confirm Install "${_labels:-$_updates}"; then softwareupdate --install --all --no-scan; fi
