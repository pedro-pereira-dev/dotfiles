# dotfiles

Configuration for my systems: symlinked user files, a Homebrew `brewfile` and macOS `defaults`.

## Scripts

```bash
curl -fsSL https://raw.githubusercontent.com/pedro-pereira-dev/dotfiles/main/dots | bash -s -- install
```

Without a clone in `~/workspace/personal/dotfiles` it downloads the latest tarball to a temporary directory and runs from there.
With a clone it runs the clone as is. Run `dots update` to refresh it.

## Usage

```
dots bootstrap --password PASS [--host NAME] [--installer URL] [--branch NAME]
                                     wipes the host disk, installs gentoo, creates the user, then install
dots update                          clone the workspace, or fetch origin and reset it hard
dots sync      [--host NAME]        links files and applies settings for the host
dots install   [--host NAME]        installs dependencies, then update and sync
```

Hosts live in `hosts/<hostname>.sh` and define `dots_setup` (dependencies) and `dots_sync` (links and settings).

## Bootstrap

From a live environment, as root:

```bash
curl -fsSL https://raw.githubusercontent.com/pedro-pereira-dev/dotfiles/main/dots | bash -s -- bootstrap --password secret
```

## Snippets

Netboot efi setup:

```bash
apt install -y curl
mkdir -p /boot/efi/netboot
curl -Lfs https://boot.netboot.xyz/ipxe/netboot.xyz-arm64.efi -o /boot/efi/netboot/netboot.xyz-arm64.efi
systemctl reboot --firmware-setup
```

Netboot alpine live ISO setup:

```bash
setup-sshd -c openssh
echo "PermitRootLogin yes" >> /etc/ssh/sshd_config
rc-service sshd restart

passwd
```

Alpine live ISO dots bootstrap execution example:

```bash
apk add bash curl util-linux e2fsprogs dosfstools tar xz coreutils grep sed gawk
curl -fsSL https://raw.githubusercontent.com/pedro-pereira-dev/dotfiles/main/dots | bash -s -- bootstrap --password test --host gsoci
```
