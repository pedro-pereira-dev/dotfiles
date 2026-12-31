#!/usr/bin/env bash
# keeps homebrew packages upgraded and in sync with the global brewfile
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
  read -rp "$1 homebrew packages? [Y/n] " _answer
  [[ -z $_answer || $_answer == [yY]* ]]
}

_is_in_sync() { [[ -z $_install && -z $_remove ]]; }

# missing and outdated packages
_list_install() {
  brew bundle check --global --no-upgrade --verbose 2>&1 | sed -n 's/^→ [A-Za-z]* \([^ ]*\) needs.*/\1/p' || true
  brew outdated --quiet 2>/dev/null || true
}
# installed packages not declared in the brewfile and unneeded dependencies
_list_remove() {
  brew autoremove --dry-run 2>/dev/null | sed '/^==>/d' || true
  brew bundle cleanup --global </dev/null 2>&1 |
    awk '/brew cleanup`:/{exit} /^(Would|Run|==>)|Do you want|Invalid input/{next} {for(i=1;i<=NF;i++) print $i}' |
    grep -Fxf <(
      brew leaves --installed-on-request
      brew list --cask -1
    ) || true
}

_prepend_path() { if [[ -d $1 && ":$PATH:" != *":$1:"* ]]; then export PATH="$1:$PATH"; fi; }
_prepend_path /opt/homebrew/bin
_prepend_path /opt/homebrew/sbin

command -v brew >/dev/null || exit 0

export HOMEBREW_NO_ENV_HINTS=1
((_force)) && export HOMEBREW_NO_ASK=1

# refreshes homebrew and lists changes
brew update || true
_install=$(_list_install 2>&1) _remove=$(_list_remove 2>&1)

_is_in_sync && exit
((_check)) && exit 1

sudo -v

# installs missing and upgrades outdated packages
if [[ -n $_install ]] && _confirm Install "$_install"; then
  brew bundle install --global --upgrade --verbose
  brew upgrade --yes
fi

# removes undeclared packages
if [[ -n $_remove ]] && _confirm Remove "$_remove"; then
  brew bundle cleanup --global --force
  brew autoremove
fi

# removes old downloads
brew cleanup --prune=all -s
