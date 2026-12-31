#!/usr/bin/env bash

_DISK=/dev/nvme0n1
_USER=chuck

_BOOT_SIZE=+1G
_SWAP_SIZE=+4G
_ROOT_SIZE=''

_DESKTOP=yes

dots_setup() {
  # installs git
  if ! command -v git >/dev/null; then
    run_as_root emerge --ask=n -1n dev-vcs/git
  fi
}

dots_sync() {
  link_file "$DOTFILES_WORKSPACE/dots" "$HOME/.local/bin/dots"

  local _confd=$DOTFILES_WORKSPACE/hosts/shared.d/conf.d
  local _hostd=$DOTFILES_WORKSPACE/hosts/gldell.d

  # modules
  sync_module basic_gentoo gldell "$@"
  sync_module basic_shell
  sync_module basic_sshd

  # network
  run_as_root install -Dm644 "$_hostd/gldell_conf_systemd_networkd.conf" '/etc/systemd/network/gldell_conf_systemd_networkd.network'
  run_as_root systemctl enable iwd.service systemd-networkd.service systemd-resolved.service
  is_bootstrap || run_as_root systemctl restart iwd.service systemd-networkd.service systemd-resolved.service
  is_bootstrap || run_as_root networkctl reload

  # graphical
  link_file "$_confd/shared_conf_alacritty.toml" "$HOME/.config/alacritty/alacritty.toml"
  link_file "$_hostd/gldell_conf_labwc_environment.conf" "$HOME/.config/labwc/environment"
  link_file "$_hostd/gldell_conf_labwc_menu.xml" "$HOME/.config/labwc/menu.xml"
  link_file "$_hostd/gldell_conf_labwc_rc.xml" "$HOME/.config/labwc/rc.xml"
  link_file "$_hostd/gldell_script_tofi_system_menu.sh" "$HOME/.local/bin/system-menu"

  # tools
  link_file "$_confd/shared_conf_git_gitconfig.ini" "$HOME/.gitconfig"
  link_file "$_confd/shared_conf_ssh_config.conf" "$HOME/.ssh/config"
  link_file "$_confd/shared_conf_tmux.conf" "$HOME/.config/tmux/tmux.conf"

  # coding
  link_file "$_confd/shared_conf_neovim_init.lua" "$HOME/.config/nvim/init.lua"
  link_file "$_confd/shared_script_code.sh" "$HOME/.local/bin/code"
  link_file "$_confd/shared_script_neovim_reloadable.sh" "$HOME/.local/bin/nvim-reloadable"

  # firewall
  sync_module basic_firewall
  if ! is_bootstrap; then
    if ! run_as_root ufw status | grep -qx 'Status: active' ||
      [[ $(run_as_root ufw show added | tail -n +2) != 'ufw limit 22/tcp' ]]; then
      run_as_root ufw --force reset >/dev/null
      run_as_root ufw limit 22/tcp >/dev/null # openssh - ssh
      run_as_root ufw --force enable >/dev/null
      run_as_root ufw status
    fi
  fi
}
