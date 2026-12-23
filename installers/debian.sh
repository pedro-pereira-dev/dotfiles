#!/usr/bin/env bash
# shellcheck disable=SC2016,SC2329
set -euo pipefail
if ! command -v debootstrap >/dev/null; then echo 'debootstrap is required' >&2 && exit 1; fi

is_aarch64() { test "$(uname -m)" = aarch64; }
is_amd64() { test "$(uname -m)" = x86_64; }

is_device() { test -e "$1"; }
is_hostname() { case $1 in '' | *[!a-zA-Z0-9-]*) return 1 ;; esac; }
is_mounted() { test -n "$(lsblk -no MOUNTPOINTS "$1")"; }
is_not_empty() { test -n "$1"; }

value_of() { case ${1:-} in -* | '') ;; *) printf '%s\n' "$1" ;; esac; }

ask() { printf '%s: ' "$1" >&2 && read -r _answer && echo "$_answer"; }
ask_default() { { _answer=$(ask "$1 [$2]") || true; } && echo "${_answer:-$2}"; }
ask_until() { while true; do _answer=$(ask "$1") && "$2" "$_answer" && echo "$_answer" && return; done; }
ask_password() {
  while true; do
    printf 'Password: ' >&2
    IFS= read -rs _answer || return 1
    echo >&2
    printf 'Confirm password: ' >&2
    IFS= read -rs _confirm || return 1
    echo >&2
    is_not_empty "$_answer" && [ "$_confirm" = "$_answer" ] && printf '%s\n' "$_answer" && return
  done
}

_boot_dev='' _swap_dev='' _root_dev=''
_hostname='' _password=''
_keymap='' _timezone=''

while [ $# -gt 0 ]; do
  _value=$(value_of "${2:-}")
  case $1 in
  --boot) _boot_dev=$_value ;;
  --swap) _swap_dev=$_value ;;
  --root) _root_dev=$_value ;;
  --hostname) _hostname=$_value ;;
  --password) _password=$_value ;;
  --keymap) _keymap=$_value ;;
  --timezone) _timezone=$_value ;;
  esac
  shift
done

if [ -z "$_boot_dev" ]; then _boot_dev=$(ask_until 'Boot device' is_device); fi
if [ -z "$_swap_dev" ]; then _swap_dev=$(ask_until 'Swap device' is_device); fi
if [ -z "$_root_dev" ]; then _root_dev=$(ask_until 'Root device' is_device); fi
if [ -z "$_hostname" ]; then _hostname=$(ask_until Hostname is_hostname); fi
if [ -z "$_password" ]; then _password=$(ask_password); fi
if [ -z "$_keymap" ]; then _keymap=$(ask_default Keymap pt); fi
if [ -z "$_timezone" ]; then _timezone=$(ask_default Timezone Europe/Lisbon); fi

echo ''
echo 'Installation details:'
echo " - CPU architecture: $(uname -m)"
echo " - Boot device: $_boot_dev"
echo " - Swap device: $_swap_dev"
echo " - Root device: $_root_dev"
echo " - Hostname: $_hostname"
echo " - Password: $_password"
echo " - Keymap: $_keymap"
echo " - Timezone: $_timezone"
echo ''
echo "All data from devices $_boot_dev $_swap_dev $_root_dev will be erased!"
printf 'Press enter to continue...' && read -r _
echo ''

if is_mounted "$_boot_dev"; then umount -A "$_boot_dev"; fi
if is_mounted "$_root_dev"; then umount -A "$_root_dev"; fi
if is_mounted "$_swap_dev"; then swapoff "$_swap_dev"; fi

mkfs.ext4 -F "$_root_dev"
mkfs.fat -F 32 "$_boot_dev"
mkswap "$_swap_dev"

mount -m "$_root_dev" /mnt
mount -m -o umask=0077 "$_boot_dev" /mnt/boot
swapon "$_swap_dev"

if is_aarch64; then _arch=arm64; fi
if is_amd64; then _arch=amd64; fi

debootstrap --arch "$_arch" sid /mnt https://deb.debian.org/debian

rm -f /mnt/etc/resolv.conf
cp -L /etc/resolv.conf /mnt/etc
mount -t proc /proc /mnt/proc
mount -R /sys /mnt/sys
mount -R /dev /mnt/dev

echo "root=UUID=$(blkid -s UUID -o value "$_root_dev") rw quiet" >/mnt/etc/kernel/cmdline
DEBIAN_FRONTEND=noninteractive \
  chroot /mnt apt update
DEBIAN_FRONTEND=noninteractive \
  chroot /mnt apt install -y systemd-boot systemd-resolved locales "linux-image-$_arch"

echo 'LANG=en_US.UTF-8' >/mnt/etc/locale.conf
echo 'en_US.UTF-8 UTF-8' >/mnt/etc/locale.gen
chroot /mnt locale-gen
echo "$_hostname" >/mnt/etc/hostname
printf 'XKBLAYOUT="%s"\n' "$_keymap" >/mnt/etc/default/keyboard
ln -sf "/usr/share/zoneinfo/$_timezone" /mnt/etc/localtime

printf '[Match]\nType=ether\n[Network]\nDHCP=yes\n' >/mnt/etc/systemd/network/20-ethernet.network
chroot /mnt systemctl enable systemd-networkd

echo "root:$_password" | chroot /mnt /usr/sbin/chpasswd
exit 0
