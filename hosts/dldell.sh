#!/usr/bin/env bash

_DISK=/dev/nvme0n1
_USER=chuck

_BOOT_SIZE=+1G
_SWAP_SIZE=+4G
_ROOT_SIZE=''

dots_setup() {
  # installs git
  if ! command -v git >/dev/null; then
    run_as_root apt install -y git
  fi
}

dots_sync() {
  link_file "$DOTFILES_WORKSPACE/dots" "$HOME/.local/bin/dots"

  local _hostd=$DOTFILES_WORKSPACE/hosts/dldell.d
  local _sharedd=$DOTFILES_WORKSPACE/hosts/shared.d

  # requirements
  link_file "$_sharedd/shared_script_maintain_debian.sh" "$HOME/.local/bin/maintain-debian"
  link_file "$_sharedd/shared_script_update.sh" "$HOME/.local/bin/update"
  link_file --root "$_hostd/dldell_conf_apt_declared_packages.conf" '/etc/apt/packages.conf'
  # [[ " $* " == *' --skip '* ]] || "$HOME/.local/bin/update" --force

  # boot
  run_as_root mkdir -p /boot/EFI/netboot
  run_as_root curl -Lfs https://boot.netboot.xyz/ipxe/netboot.xyz.efi -o /boot/EFI/netboot/netboot.xyz.efi

  # # network
  # run_as_root install -Dm644 "$_hostd/dldell_conf_systemd_networkd.conf" '/etc/systemd/network/dldell_conf_systemd_networkd.network'
  # run_as_root systemctl restart iwd.service
  # run_as_root networkctl reload

  # # bash
  # link_file "$_sharedd/shared_conf_bash_bashrc.sh" "$HOME/.bashrc"
  # link_file "$_sharedd/shared_conf_bash_bashrc_prepend_path.sh" "$HOME/.bashrc.d/prepend_path.sh"
  # link_file "$_sharedd/shared_conf_bash_bashrc_set_prompt.sh" "$HOME/.bashrc.d/set_prompt.sh"
  # link_file "$_sharedd/shared_conf_bash_profile.sh" "$HOME/.bash_profile"

  # # services
  # link_file --root "$_sharedd/shared_conf_ssh_sshd.conf" '/etc/ssh/sshd_config.d/shared_conf_ssh_sshd.conf'
  # run_as_root systemctl enable --now sshd.service
  # run_as_root systemctl restart sshd.service

  # # graphical
  # link_file "$_hostd/dldell_conf_labwc_environment.conf" "$HOME/.config/labwc/environment"
  # link_file "$_hostd/dldell_conf_labwc_menu.xml" "$HOME/.config/labwc/menu.xml"
  # link_file "$_hostd/dldell_conf_labwc_rc.xml" "$HOME/.config/labwc/rc.xml"
  # link_file "$_hostd/dldell_script_tofi_system_menu.sh" "$HOME/.local/bin/system-menu"
  # link_file "$_sharedd/shared_conf_alacritty.toml" "$HOME/.config/alacritty/alacritty.toml"

  # # tools
  # link_file "$_sharedd/shared_conf_git_gitconfig.ini" "$HOME/.gitconfig"
  # link_file "$_sharedd/shared_conf_ssh_authorized_keys.conf" "$HOME/.ssh/authorized_keys"
  # link_file "$_sharedd/shared_conf_ssh_config.conf" "$HOME/.ssh/config"
  # link_file "$_sharedd/shared_conf_tmux.conf" "$HOME/.config/tmux/tmux.conf"

  #   # coding
  #   link_file "$_sharedd/shared_conf_neovim_init.lua" "$HOME/.config/nvim/init.lua"
  #   link_file "$_sharedd/shared_script_code.sh" "$HOME/.local/bin/code"
  #   link_file "$_sharedd/shared_script_neovim_reloadable.sh" "$HOME/.local/bin/nvim-reloadable"
}
