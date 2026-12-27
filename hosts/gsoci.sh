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
  local _servicesd=$_sharedd/services.d

  # portage
  link_file --root "$_hostd/gsoci_conf_portage_package_declare.conf" '/etc/portage/package.declare'
  link_file --root "$_hostd/gsoci_conf_portage_package_keywords.conf" '/etc/portage/package.accept_keywords'
  link_file --root "$_hostd/gsoci_conf_portage_package_license.conf" '/etc/portage/package.license'
  link_file --root "$_hostd/gsoci_conf_portage_package_unmask.conf" '/etc/portage/package.unmask'
  link_file --root "$_hostd/gsoci_conf_portage_package_use.conf" '/etc/portage/package.use'
  link_file --root "$_sharedd/conf.d/shared_conf_portage_overlays.conf" '/etc/portage/repos.conf/overlays.conf'
  link_file --root "$_sharedd/conf.d/shared_conf_portage_package_mask.conf" '/etc/portage/package.mask'

  # requirements
  link_file "$_sharedd/conf.d/shared_script_maintain_podman.sh" "$HOME/.local/bin/maintain-podman"
  link_file "$_sharedd/conf.d/shared_script_maintain_portage.sh" "$HOME/.local/bin/maintain-portage"
  link_file "$_sharedd/conf.d/shared_script_update.sh" "$HOME/.local/bin/update"
  [[ " $* " == *' --skip '* ]] || "$HOME/.local/bin/update" --force

  # boot
  run_as_root mkdir -p /boot/EFI/netboot
  run_as_root curl -Lfs https://boot.netboot.xyz/ipxe/netboot.xyz-arm64.efi -o /boot/EFI/netboot/netboot.xyz-arm64.efi

  # bash
  link_file "$_sharedd/conf.d/shared_conf_bash_bashrc.sh" "$HOME/.bashrc"
  link_file "$_sharedd/conf.d/shared_conf_bash_bashrc_prepend_path.sh" "$HOME/.bashrc.d/prepend_path.sh"
  link_file "$_sharedd/conf.d/shared_conf_bash_bashrc_set_prompt.sh" "$HOME/.bashrc.d/set_prompt.sh"
  link_file "$_sharedd/conf.d/shared_conf_bash_profile.sh" "$HOME/.bash_profile"

  # firewall
  link_file --root "$_hostd/gsoci_conf_ufw_rules.conf" '/etc/ufw/dots/gsoci_conf_ufw_rules.conf'
  link_file --root "$_servicesd/ufw/shared_conf_ufw_rules.conf" '/etc/ufw/dots/shared_conf_ufw_rules.conf'
  link_file --root "$_servicesd/sshd/shared_conf_sshd_ufw_rules.conf" '/etc/ufw/dots/shared_conf_sshd_ufw_rules.conf'
  apply_ufw_rules
  run_as_root systemctl enable ufw.service
  run_as_root systemctl restart ufw.service

  # haproxy
  link_file --root "$_hostd/gsoci_conf_haproxy.conf" '/etc/haproxy/haproxy.cfg'
  link_file --root "$_hostd/gsoci_quadlet_haproxy.conf" '/etc/containers/systemd/haproxy.container'
  run_as_root systemctl daemon-reload
  run_as_root systemctl restart haproxy.service

  # sshd
  link_file "$_sharedd/conf.d/shared_conf_ssh_authorized_keys.conf" "$HOME/.ssh/authorized_keys"
  link_file --root "$_servicesd/sshd/shared_conf_sshd.conf" '/etc/ssh/sshd_config.d/shared_conf_sshd.conf'
  run_as_root systemctl enable sshd.service
  run_as_root systemctl restart sshd.service
}
