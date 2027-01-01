#!/usr/bin/env bash

configure_module_basic_firewall() {
  is_bootstrap || run_as_root systemctl enable --now ufw.service >/dev/null
  is_bootstrap || run_as_root ufw --force enable >/dev/null
}

setup_module_basic_firewall() {
  local _moduled=$DOTFILES_WORKSPACE/modules/basic_firewall.d

  link_file --root "$_moduled/basic_firewall_conf_portage_package_declare.conf" '/etc/portage/package.declare/50_module_basic_firewall.conf'
}
