#!/usr/bin/env bash
# keeps debian packages upgraded and in sync with /etc/apt/packages.conf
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

_is_in_sync() { ((${#_install[@]} + ${#_remove[@]} == 0)) && ! apt-get -s --autoremove full-upgrade | grep -qE '^(Inst|Remv) '; }

_declared() { sed -E 's/#.*//; s/[[:space:]]//g; /^$/d' /etc/apt/packages.conf | sort -u; }
_manual() { apt-mark showmanual | sort -u; }
_protected() { dpkg-query -W -f='${binary:Package} ${Essential} ${Priority}\n' | awk '$2 == "yes" || $3 == "required" || $3 == "important" {print $1}' | sort -u; }

_yes=()
((_force)) && _yes=(-y)

# refreshes package lists
_run_as_root apt update || true

# declared but missing and installed but undeclared packages
_install=() _remove=()
if [[ -f /etc/apt/packages.conf ]]; then
  mapfile -t _install < <(comm -23 <(_declared) <(_manual))
  mapfile -t _remove < <(comm -13 <(_declared) <(_manual) | comm -23 - <(_protected))
fi

_is_in_sync && exit
((_check)) && exit 1

# marks undeclared packages as auto so autoremove keeps needed dependencies
if ((${#_remove[@]})); then
  _run_as_root apt-mark auto "${_remove[@]}" >/dev/null
fi

# upgrades, installs missing and purges unneeded packages, restoring marks when declined or failed
_status=0
_run_as_root apt "${_yes[@]}" full-upgrade --autoremove --purge "${_install[@]}" || _status=$?
if ((_status)); then
  if ((${#_remove[@]})); then _run_as_root apt-mark manual "${_remove[@]}" >/dev/null; fi
  ((_status == 1)) && exit 0
  exit "$_status"
fi

# removes obsolete downloaded packages
_run_as_root apt autoclean || true
