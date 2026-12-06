#!/usr/bin/env bash
# shellcheck disable=SC2154

dots_setup() {
  # install xcode
  if ! xcode-select --print-path >/dev/null 2>&1; then
    xcode-select --install || true
    until xcode-select --print-path >/dev/null 2>&1; do
      sleep 60
    done
  fi
  # installs homebrew
  if [[ ! -x /opt/homebrew/bin/brew ]]; then
    NONINTERACTIVE=1 \
      bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi
  # sets homebrew in PATH
  if [[ ":$PATH:" != *":/opt/homebrew/bin:"* ]]; then
    export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"
  fi
  # installs git
  if ! command -v git >/dev/null; then
    brew install git
  fi
}

dots_sync() {
  link_file "$DOTFILES_WORKSPACE/dots" "$HOME/.local/bin/dots"

  local hostd=$DOTFILES_WORKSPACE/hosts/bra-m0234.d
  local sharedd=$DOTFILES_WORKSPACE/hosts/shared.d

  link_file "$hostd/brewfile.conf" "$HOME/.Brewfile"
  # updates
  link_file "$hostd/script_maintain-homebrew.sh" "$HOME/.local/bin/maintain-homebrew"
  link_file "$hostd/script_maintain-macos.sh" "$HOME/.local/bin/maintain-macos"
  link_file "$sharedd/script_update.sh" "$HOME/.local/bin/update"
  "$HOME/.local/bin/update" --force

  # installs bash
  if ! brew list --versions bash >/dev/null; then
    brew install bash
  fi
  # adds bash shell to shell list, if not already
  if ! grep -qxF "$(brew --prefix bash)/bin/bash" /etc/shells; then
    printf '%s\n' "$(brew --prefix bash)/bin/bash" | sudo tee -a /etc/shells >/dev/null
  fi
  # sets user shell to bash, if not already
  if ! dscl . -read "/Users/$USER" UserShell | grep -qxF "UserShell: $(brew --prefix bash)/bin/bash"; then
    sudo chsh -s "$(brew --prefix bash)/bin/bash" "$USER"
  fi
  # bash shell
  link_file "$sharedd/conf_bash_profile.sh" "$HOME/.bash_profile"
  link_file "$sharedd/conf_bashrc.sh" "$HOME/.bashrc"

  # terminal tools
  link_file "$sharedd/conf_alacritty.toml" "$HOME/.config/alacritty/alacritty.toml"
  link_file "$sharedd/conf_tmux.conf" "$HOME/.config/tmux/tmux.conf"

  # code
  link_file "$sharedd/conf_neovim_init.lua" "$HOME/.config/nvim/init.lua"
  link_file "$sharedd/conf_tmux.conf" "$HOME/.config/tmux/tmux.conf"
  link_file "$sharedd/script_code.sh" "$HOME/.local/bin/code"
  link_file "$sharedd/script_nvim-reloadable.sh" "$HOME/.local/bin/nvim-reloadable"

  # WIP --------------------------------------------------------------------------------------------------
  link_file "$sharedd/conf_gitconfig" "$HOME/.gitconfig"
  link_file "$sharedd/conf_gitconfig.mercedes" "$HOME/.gitconfig.mercedes"
  link_file "$sharedd/conf_script-mbio-sudo-wrapper.sh" "$HOME/.local/bin/sudo"
  link_file "$sharedd/conf_ssh.conf" "$HOME/.ssh/config"

  #
  #
  # mkdir -p "$HOME/.config/karabiner"
  # install -m 644 "$dots/darwin-karabiner.json" "$HOME/.config/karabiner/karabiner.json"
  #
  # /usr/bin/defaults import com.lwouis.alt-tab-macos "$dots/darwin-alt-tab.plist"
  #
  # mkdir -p "$HOME/Library/Application Support/Rectangle" "$HOME/.local/state/rectangle"
  # rectangle_hash=$(shasum -a 256 "$dots/darwin-rectangle.json" | cut -d' ' -f1)
  # if [[ $(cat "$HOME/.local/state/rectangle/seeded.sha256" 2>/dev/null) != "$rectangle_hash" ]]; then
  #   install -m 644 "$dots/darwin-rectangle.json" "$HOME/Library/Application Support/Rectangle/RectangleConfig.json"
  #   printf '%s\n' "$rectangle_hash" >"$HOME/.local/state/rectangle/seeded.sha256"
  # fi
  #
  #
  # darwin_settings
}
