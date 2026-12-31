#!/usr/bin/env bash
set -euo pipefail

_ask=--ask _check=0
for _arg; do
  case $_arg in
  --check) _check=1 ;;
  -f | --force) _ask=--ask=n ;;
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

command -v emerge >/dev/null || exit 0

# updates
[[ -d /var/db/repos/gentoo/.git ]] || _run_as_root rm -fr /var/db/repos/gentoo
if ((_check)); then _run_as_root emaint sync -A >/dev/null 2>&1 || true; else _run_as_root emaint sync -A || true; fi

# tracks changes to packages declarative definition
_install=() _remove=()
if [[ -d /etc/portage/package.declare ]]; then
  _declared=$(sed -E -e '/^[[:space:]]*([#]|$)/d' -e 's/[[:space:]]+#.*$//' /etc/portage/package.declare/* | sort -u)
  _installed=$(sort -u /var/lib/portage/world)
  mapfile -t _install < <(comm -23 <(printf '%s\n' "$_declared") <(printf '%s\n' "$_installed") | grep . || true)
  mapfile -t _remove < <(comm -13 <(printf '%s\n' "$_declared") <(printf '%s\n' "$_installed") | grep . || true)
fi

if ((_check)); then
  ((${#_install[@]} == 0 && ${#_remove[@]} == 0)) || exit 1
  _run_as_root emerge -DNpuq @world 2>/dev/null | grep -q '^\[' && exit 1
  exit 0
fi

_run_as_root emerge "$_ask" -DNuv @world "${_install[@]}" || {
  _rc=$?
  ((_rc == 130)) || exit "$_rc"
}
((${#_remove[@]} == 0)) || _run_as_root emerge "$_ask" --deselect "${_remove[@]}" || true
_run_as_root emerge "$_ask" -cv || true

if command -v eclean-kernel >/dev/null; then
  if [[ $_ask == --ask ]]; then _run_as_root eclean-kernel -a -n 1 -s mtime || true; else _run_as_root eclean-kernel -n 1 -s mtime; fi
fi
