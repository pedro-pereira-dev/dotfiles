#!/usr/bin/env bash
set -euo pipefail

_check=0 _status=0
for _arg; do
  case $_arg in
  --check) _check=1 ;;
  esac
done

if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then export PATH="$HOME/.local/bin:$PATH"; fi

_run() { if command -v "$1" >/dev/null; then "$@" || _status=1; fi; }

_run maintain-macos "$@"
_run maintain-homebrew "$@"
_run maintain-podman-machine "$@"

_run maintain-debian "$@"
_run maintain-portage "$@"

_run maintain-podman "$@"

if ((_check)); then exit "$_status"; fi
