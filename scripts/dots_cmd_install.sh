#!/usr/bin/env bash
# shellcheck disable=SC2016

dots_install() {
  local _host _user
  _host=$(select_host "$@") || return 1

  # defaults to the current user when the host does not define one
  source "$DOTS_ROOT/hosts/$_host.sh"
  _user=${_USER:-$(id -un)}

  dots_setup
  if is_user "$_user"; then
    dots_update
    "$DOTFILES_WORKSPACE/dots" sync --host "$_host"
    return
  fi

  # su - resets the environment, so settings are forwarded explicitly and
  # dots is piped through stdin since the target user may not be able to read it
  run_as_user "$_user" env \
    DOTFILES_BRANCH="$DOTFILES_BRANCH" \
    DOTFILES_URL="$DOTFILES_URL" \
    DOTS_BOOTSTRAP="${DOTS_BOOTSTRAP-}" \
    bash -c 'bash -s -- update && "$HOME/workspace/personal/dotfiles/dots" sync --host "$1"' _ "$_host" \
    <"$DOTS_ROOT/dots"
}
