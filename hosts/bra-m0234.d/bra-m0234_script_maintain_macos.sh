#!/usr/bin/env bash
set -euo pipefail

_check=0 _force=0
for _arg; do
  case $_arg in
  --check) _check=1 ;;
  -f | --force) _force=1 ;;
  esac
done

_is_in_sync() { [[ $_updates == *'No new software available'* ]]; }
_updates=$(softwareupdate --list 2>&1)

_apply_install() { softwareupdate --install --all --no-scan; }

_preview_install() { sed -n 's/^\* Label: //p' <<<"$_updates" | grep . || printf '%s\n' "$_updates"; }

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

_step 'Install' 'macOS updates' install
