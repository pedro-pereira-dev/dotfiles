#!/usr/bin/env bash

_DISK=/dev/sda
_USER=chuck

_BOOT_SIZE=+1G
_SWAP_SIZE=+4G
_ROOT_SIZE=''

_DOMAINS=(
  # root domains
  boarede.com
  www.boarede.com
  # test domains
  gsoci.boarede.com
  teste.boarede.com
)

dots_setup() {
  # installs git
  if ! command -v git >/dev/null; then
    run_as_root emerge --ask=n -1n dev-vcs/git
  fi
}

dots_sync() {
  link_file "$DOTFILES_WORKSPACE/dots" "$HOME/.local/bin/dots"

  local _confd=$DOTFILES_WORKSPACE/hosts/shared.d/conf.d
  local _hostd=$DOTFILES_WORKSPACE/hosts/gsoci.d
  local _servicesd=$DOTFILES_WORKSPACE/hosts/shared.d/services.d

  # portage
  link_file --root "$_confd/shared_conf_portage_overlays.conf" '/etc/portage/repos.conf/overlays.conf'
  link_file --root "$_confd/shared_conf_portage_package_mask.conf" '/etc/portage/package.mask'
  link_file --root "$_hostd/gsoci_conf_portage_package_declare.conf" '/etc/portage/package.declare'
  link_file --root "$_hostd/gsoci_conf_portage_package_keywords.conf" '/etc/portage/package.accept_keywords'
  link_file --root "$_hostd/gsoci_conf_portage_package_license.conf" '/etc/portage/package.license'
  link_file --root "$_hostd/gsoci_conf_portage_package_unmask.conf" '/etc/portage/package.unmask'
  link_file --root "$_hostd/gsoci_conf_portage_package_use.conf" '/etc/portage/package.use'

  # requirements
  link_file "$_confd/shared_script_maintain_podman.sh" "$HOME/.local/bin/maintain-podman"
  link_file "$_confd/shared_script_maintain_portage.sh" "$HOME/.local/bin/maintain-portage"
  link_file "$_confd/shared_script_update.sh" "$HOME/.local/bin/update"
  [[ " $* " == *' --skip '* ]] || "$HOME/.local/bin/update" --force

  # boot
  run_as_root mkdir -p /boot/EFI/netboot
  run_as_root curl -Lfs https://boot.netboot.xyz/ipxe/netboot.xyz-arm64.efi -o /boot/EFI/netboot/netboot.xyz-arm64.efi

  # sshd
  link_file "$_confd/shared_conf_ssh_authorized_keys.conf" "$HOME/.ssh/authorized_keys"
  link_file --root "$_servicesd/sshd/shared_conf_sshd.conf" '/etc/ssh/sshd_config.d/shared_conf_sshd.conf'
  is_bootstrap || run_as_root systemctl daemon-reload
  run_as_root systemctl enable sshd.service
  is_bootstrap || run_as_root systemctl restart sshd.service

  # bash
  link_file "$_confd/shared_conf_bash_bashrc.sh" "$HOME/.bashrc"
  link_file "$_confd/shared_conf_bash_bashrc_prepend_path.sh" "$HOME/.bashrc.d/prepend_path.sh"
  link_file "$_confd/shared_conf_bash_bashrc_set_prompt.sh" "$HOME/.bashrc.d/set_prompt.sh"
  link_file "$_confd/shared_conf_bash_profile.sh" "$HOME/.bash_profile"

  # haproxy
  local _bind _store
  _bind=$(printf 'crt %s.pem\n' "${_DOMAINS[@]}" | paste -sd ' ' -)
  _store=$(printf '%s\n' "${_DOMAINS[@]}" | sed 's/.*/  load crt &.pem acme letsencrypt domains &/')
  BIND=$_bind STORE=$_store awk '/@store@/ { print ENVIRON["STORE"]; next } { sub(/@bind@/, ENVIRON["BIND"]) } 1' "$_hostd/gsoci_conf_haproxy.conf" | run_as_root install -D -m 644 /dev/stdin /etc/haproxy/haproxy.cfg
  run_as_root install -D -m 644 "$_hostd/gsoci_conf_systemd_haproxy.ini" /etc/systemd/system/haproxy.service
  run_as_root install -D -m 755 "$_hostd/gsoci_script_haproxy_certs.sh" /usr/local/sbin/haproxy-certs
  is_bootstrap || run_as_root systemctl daemon-reload
  run_as_root systemctl enable haproxy.service
  is_bootstrap || run_as_root systemctl restart haproxy.service

  # firewall
  if ! is_bootstrap; then
    run_as_root ufw --force reset >/dev/null
    run_as_root ufw default allow outgoing >/dev/null
    run_as_root ufw default deny incoming >/dev/null
    run_as_root ufw limit 22/tcp >/dev/null  # openssh - ssh
    run_as_root ufw allow 80/tcp >/dev/null  # haproxy - http
    run_as_root ufw allow 443/tcp >/dev/null # haproxy - https
    run_as_root ufw --force enable >/dev/null
    run_as_root systemctl daemon-reload
    run_as_root systemctl enable ufw.service >/dev/null
    run_as_root systemctl restart ufw.service >/dev/null
    run_as_root ufw status
  fi
}
