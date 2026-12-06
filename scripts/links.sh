#!/usr/bin/env bash

_linked_targets=()

link_file() {
  local _sudo=()
  if [[ ${1-} == --root ]]; then _sudo=(sudo) && shift; fi
  if [[ $# -ne 2 ]]; then return 1; fi

  local _source=$1 _target=$2
  if [[ ! -f $_source && ! -d $_source ]]; then return 1; fi

  _linked_targets+=("$_target")
  if [[ -L $_target && $(readlink "$_target") == "$_source" ]]; then return 0; fi

  "${_sudo[@]+"${_sudo[@]}"}" mkdir -p "$(dirname "$_target")"
  "${_sudo[@]+"${_sudo[@]}"}" rm -fr "$_target"
  "${_sudo[@]+"${_sudo[@]}"}" ln -fsv "$_source" "$_target"
}

_find_workspace_links() {
  find "$HOME" -xdev \
    \( -path "$DOTFILES_WORKSPACE" -o -name .git \) -prune -o \
    -type l -lname "$DOTFILES_WORKSPACE/*" -print0 2>/dev/null || true
}

_is_linked() {
  local _target
  for _target in ${_linked_targets[@]+"${_linked_targets[@]}"}; do
    if [[ $1 == "$_target" ]]; then return 0; fi
  done
  return 1
}

_remove_empty_parents() {
  local _dir=$1
  while [[ $_dir == "$HOME"/* ]] && rmdir "$_dir" 2>/dev/null; do
    _dir=${_dir%/*}
  done
}

prune_stale_links() {
  local _link
  while IFS= read -r -d '' _link; do
    if _is_linked "$_link"; then continue; fi
    rm -fv "$_link"
    _remove_empty_parents "${_link%/*}"
  done < <(_find_workspace_links)
}
