#!/usr/bin/env bash
set -euo pipefail

_run_if_exists() { if command -v "$1" >/dev/null; then "$@"; fi; }

_run_if_exists maintain-macos "$@"
_run_if_exists maintain-homebrew "$@"
_run_if_exists maintain-podman-machine "$@"
