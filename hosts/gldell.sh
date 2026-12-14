#!/usr/bin/env bash
# shellcheck disable=SC2034

_DISK=/dev/nvme0n1
_USER=chuck

_BOOT_SIZE=+1G
_SWAP_SIZE=+16G
_ROOT_SIZE=''

dots_setup() {
  :
}

dots_sync() {
  link_file "$DOTFILES_WORKSPACE/dots" "$HOME/.local/bin/dots"

  echo "done"
}
