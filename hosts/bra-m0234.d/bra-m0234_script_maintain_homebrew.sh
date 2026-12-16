#!/usr/bin/env bash
set -euo pipefail

_check=0 _force=0
for _arg; do
  case $_arg in
  --check) _check=1 ;;
  -f | --force) _force=1 ;;
  esac
done

_is_in_sync() { [[ -z $(_preview_install 2>&1) && -z $(_preview_remove 2>&1) ]]; }

_apply_clean() { { brew autoremove || true; } && brew cleanup --prune=all -s; }
_apply_install() { brew bundle install --global --upgrade --verbose && brew upgrade --yes; }
_apply_remove() { brew bundle cleanup --global --force; }

_preview_clean() {
  brew autoremove --dry-run || true
  brew cleanup --prune=all -s --dry-run || true
}
_preview_install() {
  brew bundle check --global --no-upgrade --verbose 2>&1 | sed -n 's/^→ [A-Za-z]* \([^ ]*\) needs.*/\1/p' || true
  brew outdated --quiet 2>/dev/null || true
}
_preview_remove() {
  brew bundle cleanup --global </dev/null 2>&1 |
    awk '/brew cleanup`:/{exit} /^(Would|Run|==>)|Do you want|Invalid input/{next} {for(i=1;i<=NF;i++) print $i}' |
    grep -Fxf <(
      brew leaves --installed-on-request
      brew list --cask -1
    ) || true
}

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

_prepend_path() { if [[ -d $1 && ":$PATH:" != *":$1:"* ]]; then export PATH="$1:$PATH"; fi; }
_prepend_path /opt/homebrew/bin
_prepend_path /opt/homebrew/sbin
export HOMEBREW_NO_ENV_HINTS=1
((_force)) && export HOMEBREW_NO_ASK=1

brew update || true
_is_in_sync && exit
((_check)) && exit 1
"$HOME/.local/bin/sudo" -v

_step 'Install' 'homebrew packages' install
_step 'Remove' 'homebrew packages' remove
_step 'Clean up' 'homebrew packages and artifacts' clean
