#!/bin/bash
set -euo pipefail

policy_id=357 # jamf self service policy "admin for one hour"

is_admin() { /usr/bin/dsmemberutil checkmembership -U "$USER" -G admin 2>/dev/null | grep -q 'is a member'; }

if ! is_admin; then
  /usr/bin/open -g -j "jamfselfservice://content?entity=policy&id=${policy_id}&action=execute"
  for _ in {1..30}; do
    is_admin && break
    sleep 1
  done
  /usr/bin/osascript -e 'quit app "Self Service"' >/dev/null 2>&1 || true
  for _ in {1..10}; do
    /usr/bin/pgrep -u "$USER" -x osascript >/dev/null && break
    sleep 0.5
  done
  /usr/bin/pkill -u "$USER" -x osascript >/dev/null 2>&1 || true
  if ! is_admin; then
    printf 'Admin rights not granted.\n' >&2
    exit 1
  fi
fi

exec /usr/bin/sudo "$@"
