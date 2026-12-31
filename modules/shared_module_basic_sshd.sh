#!/usr/bin/env bash

sync_module_basic_sshd() {
  local _confd=$DOTFILES_WORKSPACE/hosts/shared.d/conf.d
  local _moduled=$DOTFILES_WORKSPACE/modules/basic_sshd.d

  link_file --root "$_moduled/basic_sshd_conf_portage_package_declare.conf" '/etc/portage/package.declare/50_module_basic_sshd.conf'
  [[ -x /usr/sbin/sshd ]] || run_as_root emerge --ask=n net-misc/openssh

  # sshd uses the first value read, loading this before the distribution defaults
  link_file --root "$_moduled/basic_sshd_conf_sshd.conf" '/etc/ssh/sshd_config.d/50_module_basic_sshd.conf'
  link_file "$_confd/shared_conf_ssh_authorized_keys.conf" "$HOME/.ssh/authorized_keys"
  run_as_root systemctl enable sshd.service

  # sshd refuses to start with broken includes, so they are removed and the config is validated before restarting
  run_as_root find /etc/ssh/sshd_config.d -xtype l -delete
  if ! is_bootstrap; then
    run_as_root /usr/sbin/sshd -t
    run_as_root systemctl restart sshd.service
  fi
}
