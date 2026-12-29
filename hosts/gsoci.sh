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

  # proxy
  link_file --root "$_hostd/gsoci_conf_haproxy.conf" /etc/haproxy/haproxy.cfg
  link_file --root "$_hostd/gsoci_conf_quadlet_acme.container" /etc/containers/systemd/proxy-acme.container
  link_file --root "$_hostd/gsoci_conf_quadlet_haproxy.container" /etc/containers/systemd/proxy-haproxy.container
  link_file --root "$_hostd/gsoci_conf_quadlet_proxy.pod" /etc/containers/systemd/proxy.pod
  # system account without login owning the subordinate uid ranges for rootful podman userns=auto
  id containers >/dev/null 2>&1 || run_as_root useradd --add-subids-for-system --no-create-home --shell /sbin/nologin --system containers
  printf '[Container]\nEnvironment=DOMAINS="%s"\n' "${_DOMAINS[*]}" | run_as_root install -D -m 644 /dev/stdin /etc/containers/systemd/proxy-acme.container.d/domains.conf
  # container data only accessible by root and the mapped container users
  run_as_root install -d -m 700 /data/podman /data/podman/proxy /data/podman/proxy/acme /data/podman/proxy/certs /data/podman/proxy/run
  if ! is_bootstrap; then
    run_as_root systemctl daemon-reload
    run_as_root systemctl restart proxy-acme.service proxy-haproxy.service proxy-pod.service
  fi

  # firewall
  if ! is_bootstrap; then
    run_as_root systemctl enable ufw.service >/dev/null
    run_as_root ufw deny in on podman0 >/dev/null                                      # deny containers connections to host
    run_as_root ufw allow 22/tcp >/dev/null                                            # allow ssh connections to host sshd
    run_as_root ufw route allow out on podman0 to any port 80,443 proto tcp >/dev/null # allow http and https connections to containers
    run_as_root ufw route allow in on podman0 to any port 53 >/dev/null                # allow containers dns queries to outside
    run_as_root ufw route allow in on podman0 to any port 443 proto tcp >/dev/null     # allow containers https connections to outside
    run_as_root ufw --force enable >/dev/null
  fi
  # disables llmnr and mdns listeners as ufw accepts mdns multicast before user rules letting containers reach the host
  # copies instead of linking as systemd-resolved runs with ProtectHome and cannot read files in home
  run_as_root install -Dm644 "$_hostd/gsoci_conf_systemd_resolved.conf" /etc/systemd/resolved.conf.d/gsoci_conf_systemd_resolved.conf
  is_bootstrap || run_as_root systemctl restart systemd-resolved.service
}
