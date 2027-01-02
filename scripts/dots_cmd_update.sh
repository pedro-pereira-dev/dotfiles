#!/usr/bin/env bash

dots_update() {
  # clones
  if [[ ! -d $DOTFILES_WORKSPACE/.git ]]; then
    rm -fr "$DOTFILES_WORKSPACE"
    mkdir -p "$(dirname "$DOTFILES_WORKSPACE")"
    git clone -b "$DOTFILES_BRANCH" "$DOTFILES_URL" "$DOTFILES_WORKSPACE"

  # updates, discarding any change
  else
    git -C "$DOTFILES_WORKSPACE" fetch origin --prune
    git -C "$DOTFILES_WORKSPACE" checkout -f -B "$DOTFILES_BRANCH" "origin/$DOTFILES_BRANCH"
    git -C "$DOTFILES_WORKSPACE" clean -fdx
  fi
}
