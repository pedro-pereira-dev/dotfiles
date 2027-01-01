#!/usr/bin/env bash

configure_module_basic_sshd() {
  local _confd=$DOTFILES_WORKSPACE/hosts/shared.d/conf.d
  local _moduled=$DOTFILES_WORKSPACE/modules/basic_sshd.d

  link_file "$_confd/shared_conf_ssh_authorized_keys.conf" "$HOME/.ssh/authorized_keys"
  link_file --root "$_moduled/basic_sshd_conf_sshd.conf" '/etc/ssh/sshd_config.d/50_module_basic_sshd.conf'
  run_as_root systemctl enable sshd.service
  ! systemctl is-active --quiet ufw.service || run_as_root ufw allow 22/tcp >/dev/null
}

setup_module_basic_sshd() {
  local _moduled=$DOTFILES_WORKSPACE/modules/basic_sshd.d

  link_file --root "$_moduled/basic_sshd_conf_portage_package_declare.conf" '/etc/portage/package.declare/50_module_basic_sshd.conf'
}
