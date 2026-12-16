#!/usr/bin/env bash
set -euo pipefail

_check=0 _force=0
for _arg; do
  case $_arg in
  --check) _check=1 ;;
  -f | --force) _force=1 ;;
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

_apply_clean() {
  _run_as_root emerge -cqv --ask=n
  if command -v eclean-kernel >/dev/null; then _run_as_root eclean-kernel -n 1 -s mtime; fi
}
_apply_install() {
  local -a _pkgs
  mapfile -t _pkgs < <(_preview_install)
  ((${#_pkgs[@]} == 0)) || _run_as_root emerge -qv --ask=n "${_pkgs[@]}"
}
_apply_remove() {
  local -a _pkgs
  mapfile -t _pkgs < <(_preview_remove)
  ((${#_pkgs[@]} == 0)) || _run_as_root emerge -Wqv --ask=n "${_pkgs[@]}"
}
_apply_upgrade() { _run_as_root emerge -DNquv --ask=n --backtrack=30 --with-bdeps=y @world; }

_preview_clean() { _run_as_root emerge -cp 2>/dev/null | grep -E '^ [a-z]' || true; }
_preview_install() { [[ -z $_install ]] || printf '%s\n' "$_install"; }
_preview_remove() { [[ -z $_remove ]] || printf '%s\n' "$_remove"; }
_preview_upgrade() { [[ -z $_upgrade ]] || printf '%s\n' "$_upgrade"; }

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

[[ -d /var/db/repos/gentoo/.git ]] || _run_as_root rm -fr /var/db/repos/gentoo
_run_as_root emaint sync -A || true

_install='' _remove='' _upgrade=$(_run_as_root emerge -DNpuq --backtrack=30 --with-bdeps=y @world 2>/dev/null | grep '^\[' || true)
if [[ -f /etc/portage/package.declare ]]; then
  _declared=$(sed -E -e '/^[[:space:]]*([#]|$)/d' -e 's/[[:space:]]+#.*$//' /etc/portage/package.declare | sort -u)
  _installed=$(sort -u /var/lib/portage/world)
  _install=$(comm -23 <(printf '%s\n' "$_declared") <(printf '%s\n' "$_installed"))
  _remove=$(comm -13 <(printf '%s\n' "$_declared") <(printf '%s\n' "$_installed"))
fi

[[ -z $_install && -z $_remove && -z $_upgrade ]] && exit
((_check)) && exit 1

_step 'Upgrade' 'portage packages' upgrade
_step 'Install' 'declared portage packages' install
_step 'Remove' 'undeclared portage packages' remove
_step 'Clean up' 'portage packages and old kernels' clean
