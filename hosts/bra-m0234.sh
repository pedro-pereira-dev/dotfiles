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

  link_file "$hostd/conf_brewfile" "$HOME/.Brewfile"
  link_file "$sharedd/conf_mise.toml" "$HOME/.config/mise/config.toml"
  # updates
  link_file "$hostd/script_maintain-homebrew.sh" "$HOME/.local/bin/maintain-homebrew"
  link_file "$hostd/script_maintain-macos.sh" "$HOME/.local/bin/maintain-macos"
  link_file "$sharedd/script_maintain-mise.sh" "$HOME/.local/bin/maintain-mise"
  link_file "$sharedd/script_update.sh" "$HOME/.local/bin/update"
  "$HOME/.local/bin/update" --force

  # installs bash
  if brew list --versions bash >/dev/null 2>&1; then
    # adds bash shell to shell list, if not already
    if ! grep -qxF "$(brew --prefix bash)/bin/bash" /etc/shells; then
      printf '%s\n' "$(brew --prefix bash)/bin/bash" | sudo tee -a /etc/shells >/dev/null
    fi
    # sets user shell to bash, if not already
    if ! dscl . -read "/Users/$USER" UserShell | grep -qxF "UserShell: $(brew --prefix bash)/bin/bash"; then
      sudo chsh -s "$(brew --prefix bash)/bin/bash" "$USER"
    fi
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
  # WIP --------------------------------------------------------------------------------------------------

  # forces karabiner configuration from dotfiles
  mkdir -p "$HOME/.config/karabiner"
  install -m 644 "$hostd/conf_karabiner.json" "$HOME/.config/karabiner/karabiner.json"

  # forces rectangle configuration from dotfiles if it has changed
  if ! cmp -s "$DOTFILES_WORKSPACE/hosts/bra-m0234.d/conf_rectangle.json" "$HOME/.local/state/rectangle/applied.json"; then
    osascript -e 'if application "Rectangle" is running then tell application "Rectangle" to quit'
    jq '(.defaults | map_values(.[])) + .shortcuts' "$DOTFILES_WORKSPACE/hosts/bra-m0234.d/conf_rectangle.json" |
      plutil -convert xml1 -o - - | defaults import com.knollsoft.Rectangle -
    open -a Rectangle
    mkdir -p "$HOME/.local/state/rectangle"
    cp "$DOTFILES_WORKSPACE/hosts/bra-m0234.d/conf_rectangle.json" "$HOME/.local/state/rectangle/applied.json"
  fi

  # forces alttab configuration from dotfiles
  osascript -e 'if application "AltTab" is running then tell application "AltTab" to quit'
  defaults import com.lwouis.alt-tab-macos "$hostd/conf_alttab.plist"
  open -a AltTab

  # uses sudo touch id
  local sudo_local=$'auth       optional       /opt/homebrew/lib/pam/pam_reattach.so\nauth       sufficient     pam_tid.so'
  if ! cmp -s /etc/pam.d/sudo_local - <<<"$sudo_local"; then
    sudo tee /etc/pam.d/sudo_local <<<"$sudo_local" >/dev/null
  fi

  # replace pinned apps in one write, in the order above
  local -a apps=(
    "/Applications/Alacritty.app"
    "/Applications/Google Chrome.app"
    "/Applications/Microsoft Teams.app"
    "/Applications/Microsoft Outlook.app"
  )
  local -a tiles=(-array)
  local app
  for app in "${apps[@]}"; do
    [[ -d $app ]] || continue
    tiles+=("<dict><key>tile-data</key><dict><key>file-data</key><dict><key>_CFURLString</key><string>$app</string><key>_CFURLStringType</key><integer>0</integer></dict></dict></dict>")
  done
  defaults write com.apple.dock persistent-apps "${tiles[@]}"

  # syncs Open at Login with the installed apps in this list
  local -a login_items=(
    "/Applications/Alacritty.app"
    "/Applications/Google Chrome.app"
    "/Applications/Microsoft Outlook.app"
    "/Applications/Microsoft Teams.app"
    "/Applications/Rectangle.app"
    "/Applications/Stay.app"
  )
  osascript - "${login_items[@]}" <<'APPLESCRIPT'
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
  local domain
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
  for domain in com.apple.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad; do
    defaults write "$domain" MouseHorizontalScroll -bool true                  # enables side-to-side scrolling
    defaults write "$domain" MouseMomentumScroll -bool false                   # scrolling stops after scrolling stops
    defaults write "$domain" MouseVerticalScroll -bool true                    # enables up-and-down scrolling
    defaults write "$domain" TrackpadHorizScroll -int 1                        # enables horizontal scrolling
    defaults write "$domain" TrackpadMomentumScroll -bool false                # scrolling stops when you lift your fingers
    defaults write "$domain" TrackpadScroll -bool true                         # enables up-and-down scrolling
    defaults write "$domain" TrackpadTwoFingerFromRightEdgeSwipeGesture -int 0 # swiping in from the right edge does nothing
  done

  # restarts the interface apps so they pick up the changes
  killall Dock Finder SystemUIServer ControlCenter 2>/dev/null || true
  # applies the remaining system settings
  /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
}
