#!/usr/bin/env bash
set -euo pipefail

_ask=() _check=0
for _arg; do
  case $_arg in
  --check) _check=1 ;;
  -f | --force) _ask=(-y) ;;
  esac
done

_run_as_root() {
  if [[ $EUID -eq 0 ]]; then
    "$@"
  elif command -v sudo >/dev/null; then
    sudo "$@"
  else
    su root -c "$(printf '%q ' "$@")"
  fi
}

# updates
if ((_check)); then _run_as_root apt update >/dev/null 2>&1 || true; else _run_as_root apt update || true; fi

# tracks changes to packages declarative definition
_install=() _unmark=()
if [[ -f /etc/apt/packages.conf ]]; then
  _declared=$(sed -E -e '/^[[:space:]]*([#]|$)/d' -e 's/[[:space:]]+#.*$//' /etc/apt/packages.conf | sort -u)
  _manual=$(apt-mark showmanual | sort -u)
  _protected=$(dpkg-query -W -f='${db:Status-Abbrev} ${binary:Package} ${Essential} ${Priority}\n' | awk '$1 == "ii" && ($3 == "yes" || $4 == "required" || $4 == "important") {print $2}' | sort -u)
  mapfile -t _install < <(comm -23 <(printf '%s\n' "$_declared") <(printf '%s\n' "$_manual") | grep . || true)
  mapfile -t _unmark < <(comm -13 <(printf '%s\n' "$_declared") <(printf '%s\n' "$_manual") | comm -23 - <(printf '%s\n' "$_protected") | grep . || true)
fi

if ((_check)); then
  ((${#_install[@]} == 0 && ${#_unmark[@]} == 0)) || exit 1
  apt list --upgradable 2>/dev/null | grep -q / && exit 1
  exit 0
fi

_run_as_root apt "${_ask[@]}" full-upgrade
((${#_install[@]} == 0)) || _run_as_root apt "${_ask[@]}" install "${_install[@]}"

# undeclared packages are only marked as auto so autoremove keeps any still required as dependencies
((${#_unmark[@]} == 0)) || _run_as_root apt-mark auto "${_unmark[@]}" >/dev/null
_remove=$(apt -s autoremove --purge 2>/dev/null | sed -n 's/^Purg \([^ ]*\).*/\1/p')
if [[ -n $_remove ]]; then
  _answer=y
  if ((${#_ask[@]} == 0)); then
    printf '%s\n' "$_remove"
    read -rp 'Remove debian packages? [Y/n] ' _answer
  fi
  if [[ -z $_answer || $_answer == [yY]* ]]; then
    _run_as_root apt -y autoremove --purge
  elif ((${#_unmark[@]})); then
    _run_as_root apt-mark manual "${_unmark[@]}" >/dev/null
  fi
fi
_run_as_root apt autoclean || true
