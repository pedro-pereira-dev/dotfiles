#!/usr/bin/env bash

dots_update() {
  # clones
  if [[ ! -d $DOTFILES_WORKSPACE/.git ]]; then
    rm -fr "$DOTFILES_WORKSPACE"
    mkdir -p "$(dirname "$DOTFILES_WORKSPACE")"
    git clone -b "$DOTFILES_BRANCH" "$DOTFILES_URL" "$DOTFILES_WORKSPACE"
  fi

  # tracks dotfiles changes
  local _previous
  _previous=$(git -C "$DOTFILES_WORKSPACE" rev-parse HEAD)

  # updates discarding changes
  git -C "$DOTFILES_WORKSPACE" fetch origin --prune
  git -C "$DOTFILES_WORKSPACE" checkout -f -B "$DOTFILES_BRANCH" "origin/$DOTFILES_BRANCH"
  git -C "$DOTFILES_WORKSPACE" clean -fdx

  # flags dotfiles changes
  if [[ $_previous != "$(git -C "$DOTFILES_WORKSPACE" rev-parse HEAD)" ]]; then
    export DOTFILES_UPDATED=1
  fi
}
