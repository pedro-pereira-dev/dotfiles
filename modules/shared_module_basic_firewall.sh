#!/usr/bin/env bash

sync_module_basic_firewall() {
  local _moduled=$DOTFILES_WORKSPACE/modules/basic_firewall.d

  link_file --root "$_moduled/basic_firewall_conf_portage_package_declare.conf" '/etc/portage/package.declare/50_module_basic_firewall.conf'
  [[ -x /usr/sbin/ufw ]] || run_as_root emerge --ask=n net-firewall/ufw
  # the package ships enabled with a drop policy, so starting it before the host rules exist locks out ssh
  is_bootstrap || run_as_root systemctl enable --now ufw.service >/dev/null
}
