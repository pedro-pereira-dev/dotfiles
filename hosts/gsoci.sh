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
  is_bootstrap || run_as_root systemctl daemon-reload
  run_as_root systemctl enable sshd.service
  is_bootstrap || run_as_root systemctl restart sshd.service

  # bash
  link_file "$_confd/shared_conf_bash_bashrc.sh" "$HOME/.bashrc"
  link_file "$_confd/shared_conf_bash_bashrc_prepend_path.sh" "$HOME/.bashrc.d/prepend_path.sh"
  link_file "$_confd/shared_conf_bash_bashrc_set_prompt.sh" "$HOME/.bashrc.d/set_prompt.sh"
  link_file "$_confd/shared_conf_bash_profile.sh" "$HOME/.bash_profile"

  # users
  link_file --root "$_hostd/gsoci_conf_authelia.yml" /etc/authelia/configuration.yml
  link_file --root "$_hostd/gsoci_conf_lldap_groups.json" /etc/lldap/groups.json
  link_file --root "$_hostd/gsoci_conf_lldap_users.json" /etc/lldap/users.json
  link_file --root "$_hostd/gsoci_conf_quadlet_authelia.container" /etc/containers/systemd/users-authelia.container
  link_file --root "$_hostd/gsoci_conf_quadlet_lldap.container" /etc/containers/systemd/users-lldap.container
  link_file --root "$_hostd/gsoci_conf_quadlet_users.network" /etc/containers/systemd/users.network
  link_file --root "$_hostd/gsoci_conf_quadlet_users.pod" /etc/containers/systemd/users.pod
  # socket directory readable by the haproxy pod, which runs in another uid range
  run_as_root install -d -m 755 /data/podman/users/run
  run_as_root install -d -m 700 /data/podman/users /data/podman/users/authelia /data/podman/users/lldap
  # generates missing secrets
  run_as_root podman secret exists mail-stalwart-ldap-password || openssl rand -hex 64 | tr -d '\n' | run_as_root podman secret create mail-stalwart-ldap-password - >/dev/null
  run_as_root podman secret exists users-authelia-ldap-password || openssl rand -hex 64 | tr -d '\n' | run_as_root podman secret create users-authelia-ldap-password - >/dev/null
  run_as_root podman secret exists users-authelia-oidc-hmac-secret || openssl rand -hex 64 | tr -d '\n' | run_as_root podman secret create users-authelia-oidc-hmac-secret - >/dev/null
  run_as_root podman secret exists users-authelia-oidc-jwks-key || openssl genrsa 2048 2>/dev/null | run_as_root podman secret create users-authelia-oidc-jwks-key - >/dev/null
  run_as_root podman secret exists users-authelia-oidc-linkding-secret || openssl rand -hex 64 | tr -d '\n' | run_as_root podman secret create users-authelia-oidc-linkding-secret - >/dev/null
  run_as_root podman secret exists users-authelia-oidc-vaultwarden-secret || openssl rand -hex 64 | tr -d '\n' | run_as_root podman secret create users-authelia-oidc-vaultwarden-secret - >/dev/null
  run_as_root podman secret exists users-authelia-session-secret || openssl rand -hex 64 | tr -d '\n' | run_as_root podman secret create users-authelia-session-secret - >/dev/null
  run_as_root podman secret exists users-authelia-storage-encryption-key || openssl rand -hex 64 | tr -d '\n' | run_as_root podman secret create users-authelia-storage-encryption-key - >/dev/null
  run_as_root podman secret exists users-lldap-admin-password || openssl rand -hex 64 | tr -d '\n' | run_as_root podman secret create users-lldap-admin-password - >/dev/null
  run_as_root podman secret exists users-lldap-jwt-secret || openssl rand -hex 64 | tr -d '\n' | run_as_root podman secret create users-lldap-jwt-secret - >/dev/null
  run_as_root podman secret exists users-lldap-key-seed || openssl rand -hex 64 | tr -d '\n' | run_as_root podman secret create users-lldap-key-seed - >/dev/null
  # authelia only accepts digests of the secrets linkding and vaultwarden sign in with
  run_as_root podman secret exists users-authelia-oidc-linkding-digest || run_as_root podman secret inspect --showsecret --format '{{.SecretData}}' users-authelia-oidc-linkding-secret | openssl passwd -6 -stdin | tr -d '\n' | run_as_root podman secret create users-authelia-oidc-linkding-digest - >/dev/null
  run_as_root podman secret exists users-authelia-oidc-vaultwarden-digest || run_as_root podman secret inspect --showsecret --format '{{.SecretData}}' users-authelia-oidc-vaultwarden-secret | openssl passwd -6 -stdin | tr -d '\n' | run_as_root podman secret create users-authelia-oidc-vaultwarden-digest - >/dev/null
  if ! is_bootstrap; then
    run_as_root systemctl daemon-reload
    run_as_root systemctl restart users-lldap.service users-pod.service
    # creates missing groups and the read-only users authelia and stalwart bind with before starting authelia
    run_as_root podman exec users-lldap sh -c "LLDAP_ADMIN_PASSWORD=\$(cat /run/secrets/users-lldap-admin-password) /app/bootstrap.sh" >/dev/null
    run_as_root systemctl restart users-authelia.service
  fi

  # mail
  link_file --root "$_hostd/gsoci_conf_quadlet_mail.network" /etc/containers/systemd/mail.network
  link_file --root "$_hostd/gsoci_conf_quadlet_mail.pod" /etc/containers/systemd/mail.pod
  link_file --root "$_hostd/gsoci_conf_quadlet_stalwart.container" /etc/containers/systemd/mail-stalwart.container
  link_file --root "$_hostd/gsoci_conf_stalwart.json" /etc/stalwart/config.json
  run_as_root install -d -m 700 /data/podman/mail /data/podman/mail/stalwart
  run_as_root podman secret exists mail-stalwart-admin-password || openssl rand -hex 64 | tr -d '\n' | run_as_root podman secret create mail-stalwart-admin-password - >/dev/null
  if ! is_bootstrap; then
    # applies the configuration plan in recovery mode, where only the management api listens and accepts the administrator
    printf '[Container]\nEnvironment=STALWART_RECOVERY_MODE=1\n' | run_as_root install -D -m 644 /dev/stdin /etc/containers/systemd/mail-stalwart.container.d/recovery.conf
    run_as_root systemctl daemon-reload
    run_as_root systemctl restart mail-pod.service mail-stalwart.service
    run_as_root podman exec mail-stalwart timeout 64 sh -c 'until curl -fso /dev/null http://127.0.0.1:8080/healthz/live; do sleep 1; done'
    # runs as a user inside the uid range of the pod with a writable home, which the user of the image exceeds
    run_as_root podman run --rm --pod mail --user 1000:1000 --workdir / --env HOME=/tmp --secret mail-stalwart-admin-password,type=env,target=STALWART_PASSWORD --env STALWART_URL=http://127.0.0.1:8080 --env STALWART_USER=admin --volume "$_hostd/gsoci_conf_stalwart.ndjson:/plan.ndjson:ro" ghcr.io/stalwartlabs/cli:latest apply --file /plan.ndjson --quiet 2>&1 | sed '/^Done: /d'
    run_as_root rm -r /etc/containers/systemd/mail-stalwart.container.d
    run_as_root systemctl daemon-reload
    run_as_root systemctl restart mail-pod.service mail-stalwart.service
  fi

  # utils
  link_file --root "$_hostd/gsoci_conf_glance.yml" /etc/glance/glance.yml
  link_file --root "$_hostd/gsoci_conf_quadlet_glance.container" /etc/containers/systemd/utils-glance.container
  link_file --root "$_hostd/gsoci_conf_quadlet_linkding.container" /etc/containers/systemd/utils-linkding.container
  link_file --root "$_hostd/gsoci_conf_quadlet_utils.network" /etc/containers/systemd/utils.network
  link_file --root "$_hostd/gsoci_conf_quadlet_utils.pod" /etc/containers/systemd/utils.pod
  link_file --root "$_hostd/gsoci_conf_quadlet_vaultwarden.container" /etc/containers/systemd/utils-vaultwarden.container
  run_as_root install -d -m 700 /data/podman/utils /data/podman/utils/linkding /data/podman/utils/vaultwarden
  run_as_root podman secret exists utils-vaultwarden-admin-token || openssl rand -hex 64 | tr -d '\n' | run_as_root podman secret create utils-vaultwarden-admin-token - >/dev/null
  if ! is_bootstrap; then
    run_as_root systemctl daemon-reload
    run_as_root systemctl restart utils-glance.service utils-linkding.service utils-pod.service utils-vaultwarden.service
  fi

  # proxy
  link_file --root "$_hostd/gsoci_conf_haproxy.conf" /etc/haproxy/haproxy.cfg
  link_file --root "$_hostd/gsoci_conf_haproxy_authelia.lua" /etc/haproxy/authelia.lua
  link_file --root "$_hostd/gsoci_conf_quadlet_acme.container" /etc/containers/systemd/proxy-acme.container
  link_file --root "$_hostd/gsoci_conf_quadlet_haproxy.container" /etc/containers/systemd/proxy-haproxy.container
  link_file --root "$_hostd/gsoci_conf_quadlet_proxy.pod" /etc/containers/systemd/proxy.pod
  # system account without login owning the subordinate uid ranges for rootful podman userns=auto
  id containers >/dev/null 2>&1 || run_as_root useradd --add-subids-for-system --no-create-home --shell /sbin/nologin --system containers
  # container data only accessible by root and the mapped container users
  run_as_root install -d -m 700 /data/podman /data/podman/proxy /data/podman/proxy/acme /data/podman/proxy/certs /data/podman/proxy/run
  if ! is_bootstrap; then
    run_as_root systemctl daemon-reload
    run_as_root systemctl restart proxy-acme.service proxy-haproxy.service proxy-pod.service
  fi

  # firewall
  run_as_root systemctl enable ufw.service >/dev/null
  run_as_root ufw deny in on podman0 >/dev/null                                                 # deny containers connections to host
  run_as_root ufw allow proto tcp to 0.0.0.0/0 port 22 >/dev/null                               # allow ipv4 ssh connections to host sshd, containers reach the host over ipv6 link-local
  run_as_root ufw route allow out on podman0 to any port 25,80,443,465,993 proto tcp >/dev/null # allow http, https and mail connections to containers
  run_as_root ufw route allow in on podman0 to any port 53 >/dev/null                           # allow containers dns queries to outside
  run_as_root ufw route allow in on podman0 to any port 25,443 proto tcp >/dev/null             # allow containers smtp and https connections to outside
  run_as_root ufw --force enable >/dev/null
  # disables llmnr and mdns listeners as ufw accepts mdns multicast before user rules letting containers reach the host
  # copies instead of linking as systemd-resolved runs with ProtectHome and cannot read files in home
  run_as_root install -Dm644 "$_hostd/gsoci_conf_systemd_resolved.conf" /etc/systemd/resolved.conf.d/gsoci_conf_systemd_resolved.conf
  is_bootstrap || run_as_root systemctl restart systemd-resolved.service
}
