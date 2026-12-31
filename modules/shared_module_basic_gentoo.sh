#!/usr/bin/env bash

sync_module_basic_gentoo() {
  local _host=$1
  local _confd=$DOTFILES_WORKSPACE/hosts/shared.d/conf.d
  local _hostd=$DOTFILES_WORKSPACE/hosts/$_host.d

  # portage reads these directories alphabetically, layering modules over the 00_install_gentoo base and the host last
  link_file --root "$_confd/shared_conf_portage_overlays.conf" '/etc/portage/repos.conf/50_module_basic_gentoo.conf'
  link_file --root "$_confd/shared_conf_portage_package_mask.conf" '/etc/portage/package.mask/50_module_basic_gentoo.conf'
  link_file --root "$_hostd/${_host}_conf_portage_package_declare.conf" "/etc/portage/package.declare/99_host_$_host.conf"
  link_file --root "$_hostd/${_host}_conf_portage_package_keywords.conf" "/etc/portage/package.accept_keywords/99_host_$_host.conf"
  link_file --root "$_hostd/${_host}_conf_portage_package_license.conf" "/etc/portage/package.license/99_host_$_host.conf"
  link_file --root "$_hostd/${_host}_conf_portage_package_unmask.conf" "/etc/portage/package.unmask/99_host_$_host.conf"
  link_file --root "$_hostd/${_host}_conf_portage_package_use.conf" "/etc/portage/package.use/99_host_$_host.conf"

  # requirements
  link_file "$_confd/shared_script_maintain_podman.sh" "$HOME/.local/bin/maintain-podman"
  link_file "$_confd/shared_script_maintain_portage.sh" "$HOME/.local/bin/maintain-portage"
  link_file "$_confd/shared_script_update.sh" "$HOME/.local/bin/update"
  [[ " $* " == *' --skip '* ]] || "$HOME/.local/bin/update" --force
}
