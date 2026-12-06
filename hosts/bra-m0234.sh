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
  # updates
  link_file "$hostd/script_maintain-homebrew.sh" "$HOME/.local/bin/maintain-homebrew"
  link_file "$hostd/script_maintain-macos.sh" "$HOME/.local/bin/maintain-macos"
  link_file "$sharedd/script_update.sh" "$HOME/.local/bin/update"
  "$HOME/.local/bin/update" --force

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

  # mkdir -p "$HOME/.config/karabiner"
  # install -m 644 "$hostd/conf_karabiner.json" "$HOME/.config/karabiner/karabiner.json"
  #
  # /usr/bin/defaults import com.lwouis.alt-tab-macos "$hostd/conf_alttab.plist"
  #
  # mkdir -p "$HOME/Library/Application Support/Rectangle" "$HOME/.local/state/rectangle"
  # rectangle_hash=$(shasum -a 256 "$hostd/conf_rectangle.json" | cut -d' ' -f1)
  # if [[ $(cat "$HOME/.local/state/rectangle/seeded.sha256" 2>/dev/null) != "$rectangle_hash" ]]; then
  #   install -m 644 "$hostd/conf_rectangle.json" "$HOME/Library/Application Support/Rectangle/RectangleConfig.json"
  #   printf '%s\n' "$rectangle_hash" >"$HOME/.local/state/rectangle/seeded.sha256"
  # fi
  #
  #

  local app domain
  local -a apps=(
    /Applications/Alacritty.app
    "/Applications/Google Chrome.app"
    "/Applications/Microsoft Teams.app"
    "/Applications/Microsoft Outlook.app"
  )

  _w() { defaults write "$@"; }

  # keyboard
  _w -g com.apple.keyboard.fnState -bool false
  _w -g ApplePressAndHoldEnabled -bool false
  _w -g InitialKeyRepeat -int 15
  _w -g KeyRepeat -int 2
  _w com.apple.HIToolbox AppleFnUsageType -int 0

  # mouse
  _w -g com.apple.mouse.scaling -float 1.5
  _w -g com.apple.mouse.doubleClickThreshold -float 0.15
  _w -g com.apple.scrollwheel.scaling -float 1.7
  _w -g com.apple.swipescrolldirection -bool false
  _w -g AppleEnableSwipeNavigateWithScrolls -bool false
  _w -g AppleScrollerPagingBehavior -bool true
  _w com.apple.AppleMultitouchMouse MouseButtonDivision -int 55
  _w com.apple.AppleMultitouchMouse MouseButtonMode -string OneButton
  _w com.apple.AppleMultitouchMouse MouseHorizontalScroll -int 1
  _w com.apple.AppleMultitouchMouse MouseMomentumScroll -int 1
  _w com.apple.AppleMultitouchMouse MouseOneFingerDoubleTapGesture -int 0
  _w com.apple.AppleMultitouchMouse MouseTwoFingerDoubleTapGesture -int 3
  _w com.apple.AppleMultitouchMouse MouseTwoFingerHorizSwipeGesture -int 2
  _w com.apple.AppleMultitouchMouse MouseVerticalScroll -int 1

  # trackpad
  _w -g com.apple.trackpad.forceClick -bool false
  _w -g com.apple.trackpad.scaling -float 3.0
  _w -g com.apple.trackpad.scrolling -int 1
  for domain in com.apple.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad; do
    _w "$domain" ActuateDetents -bool false
    _w "$domain" Clicking -bool true
    _w "$domain" DragLock -bool false
    _w "$domain" Dragging -bool false
    _w "$domain" FirstClickThreshold -int 1
    _w "$domain" ForceSuppressed -bool true
    _w "$domain" SecondClickThreshold -int 1
    _w "$domain" TrackpadCornerSecondaryClick -int 0
    _w "$domain" TrackpadFiveFingerPinchGesture -int 0
    _w "$domain" TrackpadFourFingerHorizSwipeGesture -int 0
    _w "$domain" TrackpadFourFingerPinchGesture -int 0
    _w "$domain" TrackpadFourFingerVertSwipeGesture -int 0
    _w "$domain" TrackpadHandResting -int 1
    _w "$domain" TrackpadHorizScroll -int 1
    _w "$domain" TrackpadMomentumScroll -bool false
    _w "$domain" TrackpadPinch -bool true
    _w "$domain" TrackpadRightClick -bool true
    _w "$domain" TrackpadRotate -bool false
    _w "$domain" TrackpadScroll -int 1
    _w "$domain" TrackpadThreeFingerDrag -bool false
    _w "$domain" TrackpadThreeFingerHorizSwipeGesture -int 0
    _w "$domain" TrackpadThreeFingerTapGesture -int 0
    _w "$domain" TrackpadThreeFingerVertSwipeGesture -int 0
    _w "$domain" TrackpadTwoFingerDoubleTapGesture -bool false
    _w "$domain" TrackpadTwoFingerFromRightEdgeSwipeGesture -int 0
    _w "$domain" USBMouseStopsTrackpad -int 1
  done

  # mission control and gestures
  _w -g com.apple.springing.delay -float 0.5
  _w -g com.apple.springing.enabled -bool false
  _w com.apple.dock enterMissionControlByTopWindowDrag -bool false
  _w com.apple.dock mru-spaces -bool false
  _w com.apple.dock showDesktopGestureEnabled -bool false
  _w com.apple.dock showMissionControlGestureEnabled -bool false

  # window management
  _w -g AppleSpacesSwitchOnActivate -bool false
  _w -g AppleWindowTabbingMode -string manual
  _w com.apple.WindowManager AppWindowGroupingBehavior -bool true
  _w com.apple.WindowManager AutoHide -bool true
  _w com.apple.WindowManager EnableStandardClickToShowDesktop -bool false
  _w com.apple.WindowManager EnableTiledWindowMargins -bool false
  _w com.apple.WindowManager EnableTilingByEdgeDrag -bool false
  _w com.apple.WindowManager EnableTilingOptionAccelerator -bool false
  _w com.apple.WindowManager EnableTopTilingByEdgeDrag -bool false
  _w com.apple.WindowManager HideDesktop -bool true
  _w com.apple.WindowManager StageManagerHideWidgets -bool true
  _w com.apple.WindowManager StandardHideDesktopIcons -bool true
  _w com.apple.WindowManager StandardHideWidgets -bool true
  _w com.apple.spaces spans-displays -bool false

  # appearance
  _w -g AppleAccentColor -int 4
  _w -g AppleActionOnDoubleClick -string None
  _w -g AppleAquaColorVariant -int 1
  _w -g AppleFontSmoothing -int 2
  _w -g AppleIconAppearanceTheme -string RegularDark
  _w -g AppleInterfaceStyle -string Dark
  _w -g AppleMenuBarVisibleInFullscreen -int 1
  _w -g AppleReduceDesktopTinting -bool false
  _w -g AppleShowAllFiles -bool true
  _w -g AppleShowScrollBars -string Always
  _w -g NSGlassTintAmount -int 1
  _w -g NSTableViewDefaultSizeMode -int 3

  # animations
  _w -g NSAutomaticWindowAnimationsEnabled -bool false
  _w -g NSWindowResizeTime -float 0.001
  _w com.apple.dock expose-animation-duration -float 0.2
  _w com.apple.dock launchanim -bool false

  # screen and accessibility
  _w -g CGDisableCursorLocationMagnification -int 1
  _w com.apple.screencapture target -string file
  _w com.apple.universalaccess differentiateWithoutColor -int 1 2>/dev/null || true
  _w com.apple.universalaccess reduceMotion -bool true 2>/dev/null || true
  _w com.apple.universalaccess reduceTransparency -bool false 2>/dev/null || true
  _w com.apple.universalaccess showToolbarButtonShapes -int 0 2>/dev/null || true
  _w com.apple.universalaccess showWindowTitlebarIcons -int 1 2>/dev/null || true

  # sound
  _w -g com.apple.sound.beep.feedback -int 1
  _w -g com.apple.sound.beep.flash -int 0
  _w -g com.apple.sound.beep.sound -string /System/Library/Sounds/Tink.aiff
  _w -g com.apple.sound.uiaudio.enabled -int 0

  # menu bar and control center
  _w -g _HIHideMenuBar -bool false
  _w com.apple.controlcenter "NSStatusItem VisibleCC Battery" -int 1
  _w com.apple.controlcenter "NSStatusItem VisibleCC BentoBox-0" -int 1
  _w com.apple.controlcenter "NSStatusItem VisibleCC Clock" -int 1
  _w com.apple.controlcenter "NSStatusItem VisibleCC NowPlaying" -int 1
  _w com.apple.controlcenter "NSStatusItem VisibleCC WiFi" -int 1
  _w com.apple.controlcenter AutoHideMenuBarOption -int 3
  _w com.apple.controlcenter RemoteLiveActivitiesEnabled -int 0
  _w com.apple.controlcenter ShowLiveActivitiesAtLockScreen -int 0
  defaults -currentHost write com.apple.controlcenter BatteryShowPercentage -bool true
  _w com.apple.menuextra.clock ShowAMPM -bool true
  _w com.apple.menuextra.clock ShowDate -int 0
  _w com.apple.menuextra.clock ShowDayOfWeek -bool true
  _w com.apple.menuextra.clock ShowSeconds -bool false

  # text input
  _w -g NSAutomaticCapitalizationEnabled -bool false
  _w -g NSAutomaticDashSubstitutionEnabled -bool false
  _w -g NSAutomaticPeriodSubstitutionEnabled -bool false
  _w -g NSAutomaticQuoteSubstitutionEnabled -bool false
  _w -g NSAutomaticSpellingCorrectionEnabled -bool false
  _w -g shouldShowRSVPDataDetectors -int 0

  # dock
  _w com.apple.dock autohide -bool false
  _w com.apple.dock expose-group-apps -bool false
  _w com.apple.dock largesize -int 16
  _w com.apple.dock magnification -bool false
  _w com.apple.dock orientation -string bottom
  _w com.apple.dock show-process-indicators -bool true
  _w com.apple.dock show-recents -bool false
  _w com.apple.dock showhidden -bool true
  _w com.apple.dock static-only -bool false
  _w com.apple.dock tilesize -int 28
  _w com.apple.dock wvous-br-corner -int 1
  _w com.apple.dock wvous-br-modifier -int 0
  _w com.apple.dock wvous-tr-corner -int 1
  _w com.apple.dock persistent-apps -array
  for app in "${apps[@]}"; do
    _w com.apple.dock persistent-apps -array-add \
      "<dict><key>tile-data</key><dict><key>file-data</key><dict><key>_CFURLString</key><string>$app</string><key>_CFURLStringType</key><integer>0</integer></dict></dict></dict>"
  done

  # finder
  _w -g AppleShowAllExtensions -bool true
  _w com.apple.finder FXDefaultSearchScope -string SCcf
  _w com.apple.finder FXEnableExtensionChangeWarning -bool false
  _w com.apple.finder FXInfoPanesExpanded -dict-add General -bool true OpenWith -bool true Privileges -bool true
  _w com.apple.finder FXPreferredViewStyle -string Nlsv
  _w com.apple.finder NewWindowTarget -string PfHm
  _w com.apple.finder OpenWindowForNewRemovableDisk -bool true
  _w com.apple.finder QuitMenuItem -bool true
  _w com.apple.finder ShowExternalHardDrivesOnDesktop -bool true
  _w com.apple.finder ShowHardDrivesOnDesktop -bool false
  _w com.apple.finder ShowMountedServersOnDesktop -bool false
  _w com.apple.finder ShowPathbar -bool true
  _w com.apple.finder ShowPreviewPane -bool false
  _w com.apple.finder ShowRemovableMediaOnDesktop -bool false
  _w com.apple.finder ShowSidebar -bool true
  _w com.apple.finder ShowStatusBar -bool true
  _w com.apple.finder _FXShowPosixPathInTitle -bool true
  _w com.apple.finder _FXSortFoldersFirst -bool true

  # documents and save panels
  _w -g NSDocumentSaveNewDocumentsToCloud -bool false
  _w -g NSNavPanelExpandedStateForSaveMode -bool true
  _w -g NSNavPanelExpandedStateForSaveMode2 -bool true
  _w -g NSNavPanelFileLastListModeForOpenModeKey -int 2
  _w -g NSNavPanelFileListModeForOpenMode2 -int 2
  _w -g NavPanelFileListModeForOpenMode -int 2
  _w -g PKOrderManagementDisabled -int 1

  # system
  _w com.apple.desktopservices DSDontWriteNetworkStores -bool true
  _w com.apple.desktopservices DSDontWriteUSBStores -bool true

  # security
  printf 'auth       optional       /opt/homebrew/lib/pam/pam_reattach.so\nauth       sufficient     pam_tid.so\n' |
    sudo tee /etc/pam.d/sudo_local >/dev/null

  # power
  sudo pmset -a sleep 0 displaysleep 10 disksleep 10 womp 0
  sudo systemsetup -setallowpowerbuttontosleepcomputer off >/dev/null 2>&1 || true
  sudo nvram StartupMute=%01

  unset -f _w
  killall Dock Finder SystemUIServer ControlCenter 2>/dev/null || true
  /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
}
