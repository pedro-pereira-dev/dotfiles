# dotfiles

Configuration for my systems: symlinked user files, a Homebrew `brewfile` and macOS `defaults`.

## Scripts

```bash
curl -fsSL https://raw.githubusercontent.com/pedro-pereira-dev/dotfiles/main/dots | bash -s -- setup --self
```

Without a clone in `~/workspace/personal/dotfiles` it downloads the latest tarball to `/tmp/dotfiles` and runs from there.
With a clone it runs the clone as is, so local changes are kept. Run `dots pull --self` to update it.

## Usage

```
dots setup     --self [--host NAME]                   links files, installs packages and applies settings
dots pull      --self|--target U@HOST [--force]       clone or fast-forward the workspace
dots update    --self [--host NAME]                   pull, then setup with the pulled code
```

Hosts live in `hosts/<hostname>.sh` and define `dots_setup_<hostname>`.
