#!/usr/bin/env bash
set -euo pipefail

_dir=/var/lib/haproxy
mapfile -t _names < <(echo 'show ssl cert' | socat - /run/haproxy/admin.sock | grep -v '^#' | grep . || true)

for _name in "${_names[@]}"; do
  echo "dump ssl cert $_name" | socat - /run/haproxy/admin.sock >"$_dir/$_name.tmp"
  if openssl x509 -noout -checkend 0 <"$_dir/$_name.tmp" 2>/dev/null; then
    mv "$_dir/$_name.tmp" "$_dir/$_name"
  else
    rm -f "$_dir/$_name.tmp"
  fi
done

if ((${#_names[@]})); then
  for _file in "$_dir"/*.pem; do
    [[ " ${_names[*]} " == *" ${_file##*/} "* ]] || rm -f "$_file"
  done
fi
