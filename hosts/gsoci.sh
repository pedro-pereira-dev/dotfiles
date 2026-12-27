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
  run_as_root systemctl enable sshd.service
  run_as_root systemctl restart sshd.service

  # bash
  link_file "$_confd/shared_conf_bash_bashrc.sh" "$HOME/.bashrc"
  link_file "$_confd/shared_conf_bash_bashrc_prepend_path.sh" "$HOME/.bashrc.d/prepend_path.sh"
  link_file "$_confd/shared_conf_bash_bashrc_set_prompt.sh" "$HOME/.bashrc.d/set_prompt.sh"
  link_file "$_confd/shared_conf_bash_profile.sh" "$HOME/.bash_profile"

  # unprivileged ports
  link_file --root "$_hostd/gsoci_conf_sysctl_unprivileged_ports.conf" '/etc/sysctl.d/gsoci_conf_sysctl_unprivileged_ports.conf'
  run_as_root sysctl --system >/dev/null

  # haproxy
  link_file --root "$_hostd/gsoci_conf_haproxy.conf" '/etc/haproxy/haproxy.cfg'
  if ! id haproxy-user >/dev/null 2>&1; then
    run_as_root useradd -m -s /usr/sbin/nologin haproxy-user
  fi
  run_as_root loginctl enable-linger haproxy-user
  run_as_root install -d -o haproxy-user -g haproxy-user /home/haproxy-user/.config /home/haproxy-user/.config/containers /home/haproxy-user/.config/containers/systemd
  link_file --root "$_hostd/gsoci_quadlet_haproxy.conf" "/home/haproxy-user/.config/containers/systemd/haproxy.container"
  run_as_root rm -f /etc/containers/systemd/haproxy.container
  run_as_root systemctl daemon-reload
  run_as_root systemctl stop haproxy.service 2>/dev/null || true
  run_as_root systemctl start "user@$(id -u haproxy-user).service"
  run_as_root runuser -u haproxy-user -- env "XDG_RUNTIME_DIR=/run/user/$(id -u haproxy-user)" systemctl --user daemon-reload
  run_as_root runuser -u haproxy-user -- env "XDG_RUNTIME_DIR=/run/user/$(id -u haproxy-user)" systemctl --user restart haproxy.service

  # firewall
  run_as_root ufw --force reset >/dev/null
  run_as_root ufw default allow outgoing >/dev/null
  run_as_root ufw default deny incoming >/dev/null
  run_as_root ufw limit 22/tcp >/dev/null # openssh - ssh
  run_as_root ufw allow 80/tcp >/dev/null # haproxy - http
  run_as_root ufw --force enable >/dev/null
  run_as_root systemctl enable ufw.service >/dev/null
  run_as_root systemctl restart ufw.service >/dev/null
  run_as_root ufw status
}
