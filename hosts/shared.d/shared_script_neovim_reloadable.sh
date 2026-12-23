#!/usr/bin/env bash
set -euo pipefail
while true; do
  status=0
  $(which nvim) "$@" || status=$?
  [ "$status" -ne 1 ] && break
done
