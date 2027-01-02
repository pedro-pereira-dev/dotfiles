#!/usr/bin/env bash
# shellcheck disable=SC2046

is_bootstrap() { [[ -n ${DOTS_BOOTSTRAP-} ]]; }

_get_partition() { lsblk -nro NAME,TYPE "$1" | awk -v n="$2" '$2 == "part" && $1 ~ n"$" {print "/dev/"$1; exit}'; }

dots_bootstrap() {
  local _host _netboot _password

  _host=$(select_host "$@") || return 1
  _password=$(_get_parameter --password "$@") || { printf 'missing required argument --password\n' >&2 && return 1; }

  source "$DOTS_ROOT/hosts/$_host.sh"

  : "${_DISK:?missing required variable _DISK}"
  : "${_USER:?missing required variable _USER}"

  : "${_BOOT_SIZE:?missing required variable _BOOT_SIZE}"
  : "${_SWAP_SIZE:?missing required variable _SWAP_SIZE}"
  : "${_ROOT_SIZE?missing required variable _ROOT_SIZE}"

  wipefs -a $(lsblk -nrpo NAME "$_DISK" | tac)
  find /dev/disk -type l -exec sh -c '[ ! -e "$1" ] && rm -f "$1"' _ {} \;
  printf 'g,n,,,%s,Y,n,,,%s,Y,n,,,%s,Y,t,1,uefi,t,2,swap,t,3,linux,w,' "$_BOOT_SIZE" "$_SWAP_SIZE" "$_ROOT_SIZE" | tr , '\n' |
    fdisk "$_DISK"

  printf '\n' |
    bash "$DOTS_ROOT/tools/install_gentoo.sh" \
      --hostname "$_host" \
      --password "$_password" \
      \
      --boot "$(_get_partition "$_DISK" 1)" \
      --swap "$(_get_partition "$_DISK" 2)" \
      --root "$(_get_partition "$_DISK" 3)" \
      \
      --keymap pt-latin9 \
      --timezone Europe/Lisbon \
      ${_DESKTOP:+--desktop}

  [[ $(uname -m) == aarch64 ]] && _netboot=netboot.xyz-arm64.efi
  [[ $(uname -m) == amd64 ]] && _netboot=netboot.xyz.efi
  mkdir -p /mnt/boot/EFI/netboot
  curl -Lfs "https://boot.netboot.xyz/ipxe/$_netboot" -o "/mnt/boot/EFI/netboot/$_netboot"

  rm -f /mnt/etc/resolv.conf
  cp -L /etc/resolv.conf /mnt/etc/resolv.conf

  chroot /mnt /bin/bash <<EOF
env-update && source /etc/profile
emerge --ask=n -1n app-admin/sudo dev-vcs/git

mkdir -p /etc/sudoers.d
echo '%wheel ALL=(ALL:ALL) ALL' > /etc/sudoers.d/00_dots_cmd_bootstrap_wheel
chmod 0440 /etc/sudoers.d/00_dots_cmd_bootstrap_wheel

groupadd -f wheel
useradd -G wheel -ms /bin/bash $_USER
echo '$_USER:$_password' | chpasswd

echo '$_USER ALL=(ALL:ALL) NOPASSWD: ALL' > /etc/sudoers.d/99_dots_cmd_bootstrap_wheel_temp
chmod 0440 /etc/sudoers.d/99_dots_cmd_bootstrap_wheel_temp

curl -fsSL ${DOTFILES_URL/github.com/raw.githubusercontent.com}/$DOTFILES_BRANCH/dots |
  DOTFILES_BRANCH=$DOTFILES_BRANCH \
  DOTFILES_URL=$DOTFILES_URL \
  DOTS_BOOTSTRAP=1 \
  DOTS_FETCHED= \
  bash -s -- install --host $_host
_status=\$?

eselect news read --quiet all
rm -f /etc/sudoers.d/99_dots_cmd_bootstrap_wheel_temp
exit \$_status
EOF

  ln -sf /run/systemd/resolve/stub-resolv.conf /mnt/etc/resolv.conf
}
