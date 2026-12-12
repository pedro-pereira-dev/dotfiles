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
dots bootstrap                       reserved, currently empty
dots update                          clone the workspace, or fetch origin and reset it hard
dots sync      [--host NAME]        links files and applies settings for the host
dots install   [--host NAME]        installs dependencies, then update and sync
```

Hosts live in `hosts/<hostname>.sh` and define `dots_setup` (dependencies) and `dots_sync` (links and settings).
