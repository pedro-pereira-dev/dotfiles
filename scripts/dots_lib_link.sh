#!/usr/bin/env bash

# targets linked during this sync
# used by prune_stale_links
_linked_targets=()

# links source to target
# with --root for targets outside home or not owned by the user
link_file() {
  local _sudo=()
  if [[ ${1-} == --root ]]; then _sudo=(run_as_root) && shift; fi
  if [[ $# -ne 2 ]]; then return 1; fi

  local _source=$1 _target=$2
  if [[ ! -e $_source ]]; then return 1; fi

  # tracks links even if unchanged to avoid pruning
  _linked_targets+=("$_target")
  if [[ -L $_target && $(readlink "$_target") == "$_source" ]]; then return 0; fi

  "${_sudo[@]+"${_sudo[@]}"}" mkdir -p "${_target%/*}"
  "${_sudo[@]+"${_sudo[@]}"}" rm -fr "$_target"
  "${_sudo[@]+"${_sudo[@]}"}" ln -fsv "$_source" "$_target"
}

# finds links to workspace
# skipping other filesystems, the default workspace and .git
# for performance
_find_workspace_links() {
  find "$HOME" -xdev \
    \( \
    -path "$DOTFILES_WORKSPACE" \
    -o -name .git \
    \) -prune \
    -o -type l -lname "$DOTFILES_WORKSPACE/*" -print 2>/dev/null || true
}

# removes directories until the first non empty parent directory
# skips empty directories outside the default user home directory
# as some root empty directories are required
_remove_empty_parents() {
  local _dir=$1
  while [[ $_dir == "$HOME"/* ]] && rmdir "$_dir" 2>/dev/null; do
    _dir=${_dir%/*}
  done
}

# removes stale links
prune_stale_links() {
  local _current _link _previous _state=$HOME/.local/state/dots/linked_targets
  _current=$(printf '%s\n' ${_linked_targets[@]+"${_linked_targets[@]}"} | sort -u)

  # tracks previous linked targets
  if [[ -f $_state ]]; then _previous=$(<"$_state"); fi
  _previous=${_previous-$(_find_workspace_links | sort -u)}

  while IFS= read -r _link; do
    # removes links pointing to the workspace
    if [[ ! -L $_link || $(readlink "$_link") != "$DOTFILES_WORKSPACE"/* ]]; then
      continue
    fi

    # removes link and empty parent directories
    if [[ $_link == "$HOME"/* ]]; then
      rm -fv "$_link"
      _remove_empty_parents "${_link%/*}"
    else
      run_as_root rm -fv "$_link"
    fi

    # iterates until previous state is equal to the current state
  done < <(comm -13 <(printf '%s\n' "$_current") <(printf '%s\n' "$_previous"))

  # writes changes on sync, only
  if [[ ! -f $_state || $_current != "$_previous" ]]; then
    mkdir -p "${_state%/*}"
    printf '%s\n' "$_current" >"$_state"
  fi
}
