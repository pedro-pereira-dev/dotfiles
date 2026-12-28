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
  local _servicesd=$DOTFILES_WORKSPACE/hosts/shared.d/services.d

  # portage
  link_file --root "$_confd/shared_conf_portage_overlays.conf" '/etc/portage/repos.conf/overlays.conf'
  link_file --root "$_confd/shared_conf_portage_package_mask.conf" '/etc/portage/package.mask'
  link_file --root "$_hostd/gldell_conf_portage_package_declare.conf" '/etc/portage/package.declare'
  link_file --root "$_hostd/gldell_conf_portage_package_keywords.conf" '/etc/portage/package.accept_keywords'
  link_file --root "$_hostd/gldell_conf_portage_package_license.conf" '/etc/portage/package.license'
  link_file --root "$_hostd/gldell_conf_portage_package_unmask.conf" '/etc/portage/package.unmask'
  link_file --root "$_hostd/gldell_conf_portage_package_use.conf" '/etc/portage/package.use'

  # requirements
  link_file "$_confd/shared_script_maintain_portage.sh" "$HOME/.local/bin/maintain-portage"
  link_file "$_confd/shared_script_update.sh" "$HOME/.local/bin/update"
  [[ " $* " == *' --skip '* ]] || "$HOME/.local/bin/update" --force

  # boot
  run_as_root mkdir -p /boot/efi/EFI/netboot
  run_as_root curl -Lfs https://boot.netboot.xyz/ipxe/netboot.xyz.efi -o /boot/efi/EFI/netboot/netboot.xyz.efi

  # network
  run_as_root install -Dm644 "$_hostd/gldell_conf_systemd_networkd.conf" '/etc/systemd/network/gldell_conf_systemd_networkd.network'
  run_as_root systemctl enable iwd.service systemd-networkd.service systemd-resolved.service
  is_bootstrap || run_as_root systemctl restart iwd.service systemd-networkd.service systemd-resolved.service
  is_bootstrap || run_as_root networkctl reload

  # bash
  link_file "$_confd/shared_conf_bash_bashrc.sh" "$HOME/.bashrc"
  link_file "$_confd/shared_conf_bash_bashrc_prepend_path.sh" "$HOME/.bashrc.d/prepend_path.sh"
  link_file "$_confd/shared_conf_bash_bashrc_set_prompt.sh" "$HOME/.bashrc.d/set_prompt.sh"
  link_file "$_confd/shared_conf_bash_profile.sh" "$HOME/.bash_profile"

  # sshd
  link_file --root "$_servicesd/sshd/shared_conf_sshd.conf" '/etc/ssh/sshd_config.d/shared_conf_sshd.conf'
  run_as_root systemctl enable sshd.service
  is_bootstrap || run_as_root systemctl restart sshd.service

  # graphical
  link_file "$_confd/shared_conf_alacritty.toml" "$HOME/.config/alacritty/alacritty.toml"
  link_file "$_hostd/gldell_conf_labwc_environment.conf" "$HOME/.config/labwc/environment"
  link_file "$_hostd/gldell_conf_labwc_menu.xml" "$HOME/.config/labwc/menu.xml"
  link_file "$_hostd/gldell_conf_labwc_rc.xml" "$HOME/.config/labwc/rc.xml"
  link_file "$_hostd/gldell_script_tofi_system_menu.sh" "$HOME/.local/bin/system-menu"

  # tools
  link_file "$_confd/shared_conf_git_gitconfig.ini" "$HOME/.gitconfig"
  link_file "$_confd/shared_conf_ssh_authorized_keys.conf" "$HOME/.ssh/authorized_keys"
  link_file "$_confd/shared_conf_ssh_config.conf" "$HOME/.ssh/config"
  link_file "$_confd/shared_conf_tmux.conf" "$HOME/.config/tmux/tmux.conf"

  # coding
  link_file "$_confd/shared_conf_neovim_init.lua" "$HOME/.config/nvim/init.lua"
  link_file "$_confd/shared_script_code.sh" "$HOME/.local/bin/code"
  link_file "$_confd/shared_script_neovim_reloadable.sh" "$HOME/.local/bin/nvim-reloadable"

  # firewall
  if ! is_bootstrap; then
    run_as_root ufw --force reset >/dev/null
    run_as_root ufw default allow outgoing >/dev/null
    run_as_root ufw default deny incoming >/dev/null
    run_as_root ufw limit 22/tcp >/dev/null # openssh - ssh
    run_as_root ufw --force enable >/dev/null
    run_as_root systemctl enable ufw.service >/dev/null
    run_as_root systemctl restart ufw.service >/dev/null
    run_as_root ufw status
  fi
}
