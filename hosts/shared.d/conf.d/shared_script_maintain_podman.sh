#!/usr/bin/env bash
set -euo pipefail

_check=0
for _arg; do
  case $_arg in
  --check) _check=1 ;;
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

[[ -z ${DOTS_BOOTSTRAP-} ]] || exit 0
command -v podman >/dev/null || exit 0

if ((_check)); then
  _run_as_root podman auto-update --dry-run --format '{{.Updated}}' 2>/dev/null | grep -q '^pending$' && exit 1
  exit 0
fi

_run_as_root podman auto-update
_run_as_root podman image prune -f
