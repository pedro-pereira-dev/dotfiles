#!/usr/bin/env bash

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
  if [[ ":$PATH:" != *':/opt/homebrew/bin:'* ]]; then
    export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"
  fi
  # installs git
  if ! command -v git >/dev/null; then
    brew install git
  fi
}

dots_sync() {
  link_file "$DOTFILES_WORKSPACE/dots" "$HOME/.local/bin/dots"

  local _confd=$DOTFILES_WORKSPACE/hosts/shared.d/conf.d
  local _hostd=$DOTFILES_WORKSPACE/hosts/bra-m0234.d

  # system packages
  link_file "$_hostd/bra-m0234_conf_homebrew_brewfile.rb" "$HOME/.Brewfile"

  # custom sudo wrapper to overcome self-service menu
  link_file "$_hostd/bra-m0234_script_sudo_mbio_wrapper.sh" "$HOME/.local/bin/sudo"

  # system updates
  link_file "$_confd/shared_script_update.sh" "$HOME/.local/bin/update"
  link_file "$_hostd/bra-m0234_script_maintain_homebrew.sh" "$HOME/.local/bin/maintain-homebrew"
  link_file "$_hostd/bra-m0234_script_maintain_macos.sh" "$HOME/.local/bin/maintain-macos"
  link_file "$_hostd/bra-m0234_script_maintain_podman_machine.sh" "$HOME/.local/bin/maintain-podman-machine"
  [[ " $* " == *' --skip '* ]] || "$HOME/.local/bin/update" --force

  # sets homebrew bash as the user shell
  if brew list --versions bash >/dev/null 2>&1; then
    local _bash
    _bash="$(brew --prefix bash)/bin/bash"
    # adds bash to the shell list, if not already
    if ! grep -qxF "$_bash" /etc/shells; then
      printf '%s\n' "$_bash" | sudo tee -a /etc/shells >/dev/null
    fi
    # sets user shell to bash, if not already
    if ! dscl . -read "/Users/$USER" UserShell | grep -qxF "UserShell: $_bash"; then
      sudo chsh -s "$_bash" "$USER"
    fi
  fi

  # bash
  link_file "$_confd/shared_conf_bash_bashrc.sh" "$HOME/.bashrc"
  link_file "$_confd/shared_conf_bash_bashrc_prepend_path.sh" "$HOME/.bashrc.d/prepend_path.sh"
  link_file "$_confd/shared_conf_bash_bashrc_set_prompt.sh" "$HOME/.bashrc.d/set_prompt.sh"
  link_file "$_confd/shared_conf_bash_profile.sh" "$HOME/.bash_profile"

  # terminal emulator
  link_file "$_confd/shared_conf_alacritty.toml" "$HOME/.config/alacritty/alacritty.toml"
  link_file "$_confd/shared_conf_tmux.conf" "$HOME/.config/tmux/tmux.conf"

  # coding tools
  link_file "$_confd/shared_conf_neovim_init.lua" "$HOME/.config/nvim/init.lua"
  link_file "$_confd/shared_script_code.sh" "$HOME/.local/bin/code"
  link_file "$_confd/shared_script_neovim_reloadable.sh" "$HOME/.local/bin/nvim-reloadable"

  # git and ssh
  link_file "$_confd/shared_conf_git_gitconfig.ini" "$HOME/.gitconfig"
  link_file "$_confd/shared_conf_git_gitconfig_mercedes.ini" "$HOME/.gitconfig.mercedes"
  link_file "$_confd/shared_conf_ssh_authorized_keys.conf" "$HOME/.ssh/authorized_keys"
  link_file "$_confd/shared_conf_ssh_config.conf" "$HOME/.ssh/config"

  # forces karabiner configuration from dotfiles, copied as karabiner replaces links when saving
  if ! cmp -s "$_hostd/bra-m0234_conf_karabiner.json" "$HOME/.config/karabiner/karabiner.json"; then
    install -D -m 644 "$_hostd/bra-m0234_conf_karabiner.json" "$HOME/.config/karabiner/karabiner.json"
  fi

  # forces rectangle configuration from dotfiles, if it has changed
  if ! cmp -s "$_hostd/bra-m0234_conf_rectangle.json" "$HOME/.local/state/rectangle/applied.json"; then
    osascript -e 'if application "Rectangle" is running then tell application "Rectangle" to quit'
    jq '(.defaults | map_values(.[])) + .shortcuts' "$_hostd/bra-m0234_conf_rectangle.json" |
      plutil -convert xml1 -o - - | defaults import com.knollsoft.Rectangle -
    open -a Rectangle
    mkdir -p "$HOME/.local/state/rectangle"
    cp "$_hostd/bra-m0234_conf_rectangle.json" "$HOME/.local/state/rectangle/applied.json"
  fi

  # forces alttab configuration from dotfiles, if it has changed
  if ! cmp -s "$_hostd/bra-m0234_conf_alttab.plist" "$HOME/.local/state/alttab/applied.plist"; then
    osascript -e 'if application "AltTab" is running then tell application "AltTab" to quit'
    defaults import com.lwouis.alt-tab-macos "$_hostd/bra-m0234_conf_alttab.plist"
    open -a AltTab
    mkdir -p "$HOME/.local/state/alttab"
    cp "$_hostd/bra-m0234_conf_alttab.plist" "$HOME/.local/state/alttab/applied.plist"
  fi

  # enables touch id for sudo
  local _sudo_local=$'auth       optional       /opt/homebrew/lib/pam/pam_reattach.so\nauth       sufficient     pam_tid.so'
  if ! cmp -s /etc/pam.d/sudo_local - <<<"$_sudo_local"; then
    sudo tee /etc/pam.d/sudo_local <<<"$_sudo_local" >/dev/null
  fi

  # snapshots the settings to restart the interface apps only if they change
  local -a _domains=(-g com.apple.desktopservices com.apple.dock com.apple.finder com.apple.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad)
  local _domain _settings
  _settings=$(for _domain in "${_domains[@]}"; do defaults read "$_domain" 2>/dev/null; done)

  # replaces pinned dock apps in one write, if they have changed
  local -a _apps=(
    '/Applications/Alacritty.app'
    '/Applications/Google Chrome.app'
    '/Applications/Microsoft Teams.app'
    '/Applications/Microsoft Outlook.app'
  )
  local -a _tiles=(-array) _urls=()
  local _app _url
  for _app in "${_apps[@]}"; do
    [[ -d $_app ]] || continue
    _url="file://${_app// /%20}/"
    _urls+=("$_url")
    _tiles+=("<dict><key>tile-data</key><dict><key>file-data</key><dict><key>_CFURLString</key><string>$_url</string><key>_CFURLStringType</key><integer>15</integer></dict></dict></dict>")
  done
  if [[ $(defaults read com.apple.dock persistent-apps 2>/dev/null | sed -n 's/^ *"_CFURLString" = "\(.*\)";$/\1/p') != "$(printf '%s\n' "${_urls[@]}")" ]]; then
    defaults write com.apple.dock persistent-apps "${_tiles[@]}"
  fi

  # syncs 'open at login' with the installed apps in this list
  local -a _login_items=(
    '/Applications/Alacritty.app'
    '/Applications/Google Chrome.app'
    '/Applications/Microsoft Outlook.app'
    '/Applications/Microsoft Teams.app'
    '/Applications/Rectangle.app'
    '/Applications/Stay.app'
  )
  osascript - "${_login_items[@]}" <<'APPLESCRIPT'
on run appPaths
  tell application "System Events"
    set installedPaths to {}
    repeat with appPath in appPaths
      if exists disk item (contents of appPath) then set end of installedPaths to contents of appPath
    end repeat
    repeat with i from (count login items) to 1 by -1
      if path of login item i is not in installedPaths then delete login item i
    end repeat
    repeat with appPath in installedPaths
      if (contents of appPath) is not in (path of every login item) then
        make login item at end with properties {path:contents of appPath, hidden:false}
      end if
    end repeat
  end tell
end run
APPLESCRIPT

  # overrides settings not in the ui
  defaults write -g AppleFontSmoothing -int 2                                  # smooths the edges of on-screen text
  defaults write -g ApplePressAndHoldEnabled -bool false                       # holding a letter repeats it instead of showing accent choices
  defaults write -g AppleShowAllFiles -bool true                               # shows hidden files
  defaults write -g NSAutomaticWindowAnimationsEnabled -bool false             # opens and closes windows without animation
  defaults write -g NSWindowResizeTime -float 0.001                            # shortens animated appkit window resizes
  defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true # prevents .ds_store files on network drives
  defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true     # prevents .ds_store files on external drives
  defaults write com.apple.dock enterMissionControlByTopWindowDrag -bool false # dragging a window to the top does not open mission control
  defaults write com.apple.dock launchanim -bool false                         # stops the dock icon from bouncing when an app opens
  defaults write com.apple.finder QuitMenuItem -bool true                      # adds quit to the finder menu
  defaults write com.apple.finder _FXShowPosixPathInTitle -bool true           # shows the full file path in finder window titles
  for _domain in com.apple.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad; do
    defaults write "$_domain" MouseMomentumScroll -bool false                   # scrolling stops after scrolling stops
    defaults write "$_domain" TrackpadMomentumScroll -bool false                # scrolling stops when you lift your fingers
    defaults write "$_domain" TrackpadTwoFingerFromRightEdgeSwipeGesture -int 0 # swiping in from the right edge does nothing
  done

  # restarts the interface apps and applies the system settings, if any has changed
  if [[ $(for _domain in "${_domains[@]}"; do defaults read "$_domain" 2>/dev/null; done) != "$_settings" ]]; then
    killall Dock Finder SystemUIServer ControlCenter 2>/dev/null || true
    /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
  fi
}
