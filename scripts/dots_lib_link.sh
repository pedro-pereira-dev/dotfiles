#!/usr/bin/env bash

_linked_targets=()

link_file() {
  local _sudo=()
  if [[ ${1-} == --root ]]; then _sudo=(run_as_root) && shift; fi
  if [[ $# -ne 2 ]]; then return 1; fi

  local _source=$1 _target=$2
  if [[ ! -e $_source ]]; then return 1; fi

  _linked_targets+=("$_target")
  if [[ -L $_target && $(readlink "$_target") == "$_source" ]]; then return 0; fi

  "${_sudo[@]+"${_sudo[@]}"}" mkdir -p "${_target%/*}"
  "${_sudo[@]+"${_sudo[@]}"}" rm -fr "$_target"
  "${_sudo[@]+"${_sudo[@]}"}" ln -fsv "$_source" "$_target"
}

_find_workspace_links() {
  find "$HOME" -xdev \
    \( -path "$DOTFILES_WORKSPACE" -o -name .git \) -prune -o \
    -type l -lname "$DOTFILES_WORKSPACE/*" -print 2>/dev/null || true
}

_remove_empty_parents() {
  local _dir=$1
  while [[ $_dir == "$HOME"/* ]] && rmdir "$_dir" 2>/dev/null; do
    _dir=${_dir%/*}
  done
}

# removes links from the previous sync that are no longer linked
# scanning home only on the first sync
prune_stale_links() {
  local _current _link _previous _state=$HOME/.local/state/dots/linked_targets
  _current=$(printf '%s\n' ${_linked_targets[@]+"${_linked_targets[@]}"} | sort -u)
  if [[ -f $_state ]]; then _previous=$(<"$_state"); else _previous=$(_find_workspace_links | sort -u); fi
  while IFS= read -r _link; do
    if [[ ! -L $_link || $(readlink "$_link") != "$DOTFILES_WORKSPACE"/* ]]; then continue; fi
    if [[ $_link == "$HOME"/* ]]; then
      rm -fv "$_link"
      _remove_empty_parents "${_link%/*}"
    else
      run_as_root rm -fv "$_link"
    fi
  done < <(comm -13 <(printf '%s\n' "$_current") <(printf '%s\n' "$_previous"))
  if [[ ! -f $_state || $_current != "$_previous" ]]; then
    mkdir -p "${_state%/*}"
    printf '%s\n' "$_current" >"$_state"
  fi
}
