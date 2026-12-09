#!/usr/bin/env bash
set -euo pipefail

_check=0 _force=0
for _arg; do
  case $_arg in
  --check) _check=1 ;;
  -f | --force) _force=1 ;;
  esac
done

_preview() {
  local _output _status
  _output=$(mise "$@" --dry-run-code 2>&1) && return 0
  _status=$?
  if ((_check || _status != 1)); then return "$_status"; fi
  printf '%s\n' "$_output"
}

_apply_prune() { mise prune --yes; }
_apply_upgrade() { mise upgrade --global --yes; }

_preview_prune() { _preview prune; }
_preview_upgrade() { _preview upgrade --global; }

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

_step 'Upgrade' 'mise tools' upgrade
_step 'Prune' 'unused mise tool versions' prune
