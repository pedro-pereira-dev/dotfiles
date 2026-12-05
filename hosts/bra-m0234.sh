#!/usr/bin/env bash
# shellcheck disable=SC2154

dots_setup() {
  darwin_install_xcode
  darwin_install_homebrew
  if ! command -v git >/dev/null; then brew install git; fi
}

dots_sync() {
  echo "ok!"
  # local dots=$DOTFILES_WORKSPACE/dotfiles bash=/opt/homebrew/bin/bash rectangle_hash _bin
  #
  # link_file "$DOTFILES_WORKSPACE/dots" "$HOME/.local/bin/dots"
  # for _bin in "$dots"/bin/*; do
  #   link_file "$_bin" "$HOME/.local/bin/$(basename "$_bin")"
  # done
  # link_file "$dots/alacritty.toml" "$HOME/.config/alacritty/alacritty.toml"
  # link_file "$dots/bash_profile.sh" "$HOME/.bash_profile"
  # link_file "$dots/bashrc.sh" "$HOME/.bashrc"
  # link_file "$dots/bordersrc" "$HOME/.config/borders/bordersrc"
  # link_file "$dots/brewfile" "$HOME/.Brewfile"
  # link_file "$dots/code" "$HOME/.local/bin/code"
  # link_file "$dots/gitconfig" "$HOME/.gitconfig"
  # link_file "$dots/gitconfig.mercedes" "$HOME/.gitconfig.mercedes"
  # link_file "$dots/nvim" "$HOME/.config/nvim"
  # link_file "$dots/nvim-reloadable" "$HOME/.local/bin/nvim-reloadable"
  # link_file "$dots/script-mbio-sudo-wrapper.sh" "$HOME/.local/bin/sudo"
  # link_file "$dots/sketchybar" "$HOME/.config/sketchybar"
  # link_file "$dots/ssh.conf" "$HOME/.ssh/config"
  # link_file "$dots/tmux.conf" "$HOME/.config/tmux/tmux.conf"
  # prune_stale_links
  #
  # "$HOME/.local/bin/update" --force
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
  # if ! grep -qxF "$bash" /etc/shells; then printf '%s\n' "$bash" | sudo tee -a /etc/shells >/dev/null; fi
  # if ! dscl . -read "/Users/$USER" UserShell | grep -qxF "UserShell: $bash"; then sudo chsh -s "$bash" "$USER"; fi
  #
  # darwin_settings
}
