#!/usr/bin/env bash
# shellcheck disable=SC2016,SC2329
set -euo pipefail

is_aarch64() { test "$(uname -m)" = aarch64; }
is_amd64() { test "$(uname -m)" = x86_64; }

is_device() { test -e "$1"; }
is_hostname() { case $1 in '' | *[!a-zA-Z0-9-]*) return 1 ;; esac; }
is_mounted() { test -n "$(lsblk -no MOUNTPOINTS "$1")"; }
is_not_empty() { test -n "$1"; }

value_of() { case ${1:-} in -* | '') ;; *) printf '%s\n' "$1" ;; esac; }

ask() { printf '%s: ' "$1" >&2 && read -r _answer && echo "$_answer"; }
ask_default() { { _answer=$(ask "$1 [$2]") || true; } && echo "${_answer:-$2}"; }
ask_until() { while true; do _answer=$(ask "$1") || return 1; "$2" "$_answer" && echo "$_answer" && return; done; }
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
  if [ -n "$_value" ]; then shift 2; else shift; fi
done

if [ -z "$_boot_dev" ]; then _boot_dev=$(ask_until 'Boot device' is_device); fi
if [ -z "$_swap_dev" ]; then _swap_dev=$(ask_until 'Swap device' is_device); fi
if [ -z "$_root_dev" ]; then _root_dev=$(ask_until 'Root device' is_device); fi
if [ -z "$_hostname" ]; then _hostname=$(ask_until Hostname is_hostname); fi
if [ -z "$_password" ]; then _password=$(ask_password); fi
if [ -z "$_keymap" ]; then _keymap=$(ask_default Keymap pt-latin9); fi
if [ -z "$_timezone" ]; then _timezone=$(ask_default Timezone Europe/Lisbon); fi

echo ''
echo 'Installation details:'
echo " - CPU architecture: $(uname -m)"
echo " - Boot device: $_boot_dev"
echo " - Swap device: $_swap_dev"
echo " - Root device: $_root_dev"
echo " - Hostname: $_hostname"
echo ' - Password: ********'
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
swapon "$_swap_dev"

_aarch64_url=http://os.archlinuxarm.org/os/ArchLinuxARM-aarch64-latest.tar.gz
_amd64_url=https://geo.mirror.pkgbuild.com/iso/latest/archlinux-bootstrap-x86_64.tar.zst

if is_aarch64; then _url=$_aarch64_url _image=Image _kernel=linux-aarch64; fi
if is_amd64; then _url=$_amd64_url _image=vmlinuz-linux _kernel=linux; fi

echo 'Downloading latest arch linux release...'
curl -Lf# -o /mnt/archlinux.tar "$_url"
tar xpf /mnt/archlinux.tar -C /mnt --strip-components=1 --numeric-owner
rm -f /mnt/archlinux.tar
mount -m -o umask=0077 "$_boot_dev" /mnt/boot

rm -f /mnt/etc/resolv.conf
cp -L /etc/resolv.conf /mnt/etc
mount -t proc /proc /mnt/proc
mount -R /sys /mnt/sys
mount -R /dev /mnt/dev

echo "KEYMAP=$_keymap" >/mnt/etc/vconsole.conf
if is_amd64; then echo 'Server = https://geo.mirror.pkgbuild.com/$repo/os/$arch' >>/mnt/etc/pacman.d/mirrorlist; fi

chroot /mnt /bin/bash -c 'pacman-key --init'
chroot /mnt /bin/bash -c 'pacman-key --populate'
chroot /mnt /bin/bash -c "pacman -Syu --noconfirm base $_kernel linux-firmware"

echo 'LANG=en_US.UTF-8' >/mnt/etc/locale.conf
echo 'en_US.UTF-8 UTF-8' >/mnt/etc/locale.gen
ln -sf "/usr/share/zoneinfo/$_timezone" /mnt/etc/localtime
echo "$_hostname" >/mnt/etc/hostname
chroot /mnt /bin/bash -c 'locale-gen'

chroot /mnt /bin/bash -c 'bootctl install'
printf 'title Arch Linux\nlinux /%s\ninitrd /initramfs-linux.img\noptions root=UUID=%s rw\n' "$_image" "$(blkid -s UUID -o value "$_root_dev")" >/mnt/boot/loader/entries/arch.conf

printf '[Match]\nType=ether\n[Network]\nDHCP=yes\n' >/mnt/etc/systemd/network/20-ethernet.network
chroot /mnt /bin/bash -c 'systemctl enable systemd-networkd systemd-resolved'

echo "root:$_password" | chroot /mnt /usr/sbin/chpasswd
ln -sf /run/systemd/resolve/stub-resolv.conf /mnt/etc/resolv.conf
umount -R /mnt
swapoff "$_swap_dev"
exit 0
