#!/usr/bin/env bash

_DISK=/dev/sda
_USER=chuck

_BOOT_SIZE=+1G
_SWAP_SIZE=+4G
_ROOT_SIZE=''

dots_setup() {
  # installs git
  if ! command -v git >/dev/null; then
    run_as_root emerge --ask=n -1n dev-vcs/git
  fi
}

dots_sync() {
  link_file "$DOTFILES_WORKSPACE/dots" "$HOME/.local/bin/dots"

  local _hostd=$DOTFILES_WORKSPACE/hosts/gsoci.d
  local _sharedd=$DOTFILES_WORKSPACE/hosts/shared.d

  # portage
  link_file --root "$_hostd/gsoci_conf_portage_package_declare.conf" '/etc/portage/package.declare'
  link_file --root "$_hostd/gsoci_conf_portage_package_keywords.conf" '/etc/portage/package.accept_keywords'
  link_file --root "$_hostd/gsoci_conf_portage_package_license.conf" '/etc/portage/package.license'
  link_file --root "$_hostd/gsoci_conf_portage_package_unmask.conf" '/etc/portage/package.unmask'
  link_file --root "$_hostd/gsoci_conf_portage_package_use.conf" '/etc/portage/package.use'
  link_file --root "$_sharedd/shared_conf_portage_overlays.conf" '/etc/portage/repos.conf/overlays.conf'
  link_file --root "$_sharedd/shared_conf_portage_package_mask.conf" '/etc/portage/package.mask'

  # requirements
  link_file "$_sharedd/shared_script_maintain_portage.sh" "$HOME/.local/bin/maintain-portage"
  link_file "$_sharedd/shared_script_update.sh" "$HOME/.local/bin/update"
  [[ " $* " == *' --skip '* ]] || "$HOME/.local/bin/update" --force

  # boot
  run_as_root mkdir -p /boot/efi/EFI/netboot
  run_as_root curl -Lfs https://boot.netboot.xyz/ipxe/netboot.xyz-arm64.efi -o /boot/efi/EFI/netboot/netboot.xyz-arm64.efi

  # bash
  link_file "$_sharedd/shared_conf_bash_bashrc.sh" "$HOME/.bashrc"
  link_file "$_sharedd/shared_conf_bash_bashrc_prepend_path.sh" "$HOME/.bashrc.d/prepend_path.sh"
  link_file "$_sharedd/shared_conf_bash_bashrc_set_prompt.sh" "$HOME/.bashrc.d/set_prompt.sh"
  link_file "$_sharedd/shared_conf_bash_profile.sh" "$HOME/.bash_profile"

  # services
  link_file --root "$_sharedd/shared_conf_ssh_sshd.conf" '/etc/ssh/sshd_config.d/shared_conf_ssh_sshd.conf'
  run_as_root systemctl enable --now sshd.service
  run_as_root systemctl restart sshd.service

  # tools
  link_file "$_sharedd/shared_conf_git_gitconfig.ini" "$HOME/.gitconfig"
  link_file "$_sharedd/shared_conf_ssh_authorized_keys.conf" "$HOME/.ssh/authorized_keys"
  link_file "$_sharedd/shared_conf_ssh_config.conf" "$HOME/.ssh/config"
  link_file "$_sharedd/shared_conf_tmux.conf" "$HOME/.config/tmux/tmux.conf"

  # coding
  link_file "$_sharedd/shared_conf_neovim_init.lua" "$HOME/.config/nvim/init.lua"
  link_file "$_sharedd/shared_script_code.sh" "$HOME/.local/bin/code"
  link_file "$_sharedd/shared_script_neovim_reloadable.sh" "$HOME/.local/bin/nvim-reloadable"
}
