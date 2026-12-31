#!/usr/bin/env bash

sync_module_basic_firewall() {
  local _moduled=$DOTFILES_WORKSPACE/modules/basic_firewall.d

  link_file --root "$_moduled/basic_firewall_conf_portage_package_declare.conf" '/etc/portage/package.declare/50_module_basic_firewall.conf'
  [[ -x /usr/sbin/ufw ]] || run_as_root emerge --ask=n net-firewall/ufw
  run_as_root systemctl enable ufw.service >/dev/null
}
