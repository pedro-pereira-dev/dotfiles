#!/usr/bin/env bash

_DISK=/dev/nvme0n1
_USER=chuck

_BOOT_SIZE=+1G
_SWAP_SIZE=+16G
_ROOT_SIZE=''

dots_setup() {
  # installs git
  if ! command -v git >/dev/null; then
    run_as_root emerge --ask=n -1n dev-vcs/git
  fi
}

dots_sync() {
  link_file "$DOTFILES_WORKSPACE/dots" "$HOME/.local/bin/dots"

  echo "done"
}
