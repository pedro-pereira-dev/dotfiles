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

  # WIP --------------------------------------------------------------------------------------------------
  link_file "$sharedd/conf_gitconfig" "$HOME/.gitconfig"
  link_file "$sharedd/conf_gitconfig.mercedes" "$HOME/.gitconfig.mercedes"
  link_file "$sharedd/conf_script-mbio-sudo-wrapper.sh" "$HOME/.local/bin/sudo"
  link_file "$sharedd/conf_ssh.conf" "$HOME/.ssh/config"

  local -a apps=(
    /Applications/Alacritty.app
    "/Applications/Google Chrome.app"
    "/Applications/Microsoft Teams.app"
    "/Applications/Microsoft Outlook.app"
  )

  # keyboard
  defaults write -g ApplePressAndHoldEnabled -bool false
  defaults write -g InitialKeyRepeat -int 15
  defaults write -g KeyRepeat -int 2
  defaults write -g com.apple.keyboard.fnState -bool false
  defaults write com.apple.HIToolbox AppleFnUsageType -int 0

  # mouse
  defaults write -g com.apple.mouse.scaling -float 1.5
  defaults write -g com.apple.mouse.doubleClickThreshold -float 0.15
  defaults write -g com.apple.scrollwheel.scaling -float 1.7
  defaults write -g com.apple.swipescrolldirection -bool false
  defaults write -g AppleEnableSwipeNavigateWithScrolls -bool false
  defaults write -g AppleScrollerPagingBehavior -bool true
  defaults write com.apple.AppleMultitouchMouse MouseButtonDivision -int 55
  defaults write com.apple.AppleMultitouchMouse MouseButtonMode -string OneButton
  defaults write com.apple.AppleMultitouchMouse MouseHorizontalScroll -int 1
  defaults write com.apple.AppleMultitouchMouse MouseMomentumScroll -int 1
  defaults write com.apple.AppleMultitouchMouse MouseOneFingerDoubleTapGesture -int 0
  defaults write com.apple.AppleMultitouchMouse MouseTwoFingerDoubleTapGesture -int 3
  defaults write com.apple.AppleMultitouchMouse MouseTwoFingerHorizSwipeGesture -int 2
  defaults write com.apple.AppleMultitouchMouse MouseVerticalScroll -int 1

  # trackpad
  defaults write -g com.apple.trackpad.forceClick -bool false
  defaults write -g com.apple.trackpad.scaling -float 3.0
  defaults write -g com.apple.trackpad.scrolling -int 1

  local domain
  for domain in com.apple.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad; do
    defaults write "$domain" ActuateDetents -bool false
    defaults write "$domain" Clicking -bool true
    defaults write "$domain" DragLock -bool false
    defaults write "$domain" Dragging -bool false
    defaults write "$domain" FirstClickThreshold -int 1
    defaults write "$domain" ForceSuppressed -bool true
    defaults write "$domain" SecondClickThreshold -int 1
    defaults write "$domain" TrackpadCornerSecondaryClick -int 0
    defaults write "$domain" TrackpadFiveFingerPinchGesture -int 0
    defaults write "$domain" TrackpadFourFingerHorizSwipeGesture -int 0
    defaults write "$domain" TrackpadFourFingerPinchGesture -int 0
    defaults write "$domain" TrackpadFourFingerVertSwipeGesture -int 0
    defaults write "$domain" TrackpadHandResting -int 1
    defaults write "$domain" TrackpadHorizScroll -int 1
    defaults write "$domain" TrackpadMomentumScroll -bool false
    defaults write "$domain" TrackpadPinch -bool true
    defaults write "$domain" TrackpadRightClick -bool true
    defaults write "$domain" TrackpadRotate -bool false
    defaults write "$domain" TrackpadScroll -int 1
    defaults write "$domain" TrackpadThreeFingerDrag -bool false
    defaults write "$domain" TrackpadThreeFingerHorizSwipeGesture -int 0
    defaults write "$domain" TrackpadThreeFingerTapGesture -int 0
    defaults write "$domain" TrackpadThreeFingerVertSwipeGesture -int 0
    defaults write "$domain" TrackpadTwoFingerDoubleTapGesture -bool false
    defaults write "$domain" TrackpadTwoFingerFromRightEdgeSwipeGesture -int 0
    defaults write "$domain" USBMouseStopsTrackpad -int 1
  done

  # mission control and gestures
  defaults write -g com.apple.springing.delay -float 0.5
  defaults write -g com.apple.springing.enabled -bool false
  defaults write com.apple.dock enterMissionControlByTopWindowDrag -bool false
  defaults write com.apple.dock mru-spaces -bool false
  defaults write com.apple.dock showDesktopGestureEnabled -bool false
  defaults write com.apple.dock showMissionControlGestureEnabled -bool false

  # window management
  defaults write -g AppleSpacesSwitchOnActivate -bool false
  defaults write -g AppleWindowTabbingMode -string manual
  defaults write com.apple.WindowManager AppWindowGroupingBehavior -bool true
  defaults write com.apple.WindowManager AutoHide -bool true
  defaults write com.apple.WindowManager EnableStandardClickToShowDesktop -bool false
  defaults write com.apple.WindowManager EnableTiledWindowMargins -bool false
  defaults write com.apple.WindowManager EnableTilingByEdgeDrag -bool false
  defaults write com.apple.WindowManager EnableTilingOptionAccelerator -bool false
  defaults write com.apple.WindowManager EnableTopTilingByEdgeDrag -bool false
  defaults write com.apple.WindowManager HideDesktop -bool true
  defaults write com.apple.WindowManager StageManagerHideWidgets -bool true
  defaults write com.apple.WindowManager StandardHideDesktopIcons -bool true
  defaults write com.apple.WindowManager StandardHideWidgets -bool true
  defaults write com.apple.spaces spans-displays -bool false

  # appearance
  defaults write -g AppleAccentColor -int 4
  defaults write -g AppleActionOnDoubleClick -string None
  defaults write -g AppleAquaColorVariant -int 1
  defaults write -g AppleFontSmoothing -int 2
  defaults write -g AppleIconAppearanceTheme -string RegularDark
  defaults write -g AppleInterfaceStyle -string Dark
  defaults write -g AppleMenuBarVisibleInFullscreen -int 1
  defaults write -g AppleReduceDesktopTinting -bool false
  defaults write -g AppleShowAllFiles -bool true
  defaults write -g AppleShowScrollBars -string Always
  defaults write -g NSGlassTintAmount -int 1
  defaults write -g NSTableViewDefaultSizeMode -int 3

  # animations
  defaults write -g NSAutomaticWindowAnimationsEnabled -bool false
  defaults write -g NSWindowResizeTime -float 0.001
  defaults write com.apple.dock expose-animation-duration -float 0.2
  defaults write com.apple.dock launchanim -bool false

  # screen and accessibility
  defaults write -g CGDisableCursorLocationMagnification -int 1
  defaults write com.apple.screencapture target -string file
  defaults write com.apple.universalaccess differentiateWithoutColor -int 1 2>/dev/null || true
  defaults write com.apple.universalaccess reduceMotion -bool true 2>/dev/null || true
  defaults write com.apple.universalaccess reduceTransparency -bool false 2>/dev/null || true
  defaults write com.apple.universalaccess showToolbarButtonShapes -int 0 2>/dev/null || true
  defaults write com.apple.universalaccess showWindowTitlebarIcons -int 1 2>/dev/null || true

  # sound
  defaults write -g com.apple.sound.beep.feedback -int 1
  defaults write -g com.apple.sound.beep.flash -int 0
  defaults write -g com.apple.sound.beep.sound -string /System/Library/Sounds/Tink.aiff
  defaults write -g com.apple.sound.uiaudio.enabled -int 0

  # menu bar and control center
  defaults write -g _HIHideMenuBar -bool false
  defaults write com.apple.controlcenter "NSStatusItem VisibleCC Battery" -int 1
  defaults write com.apple.controlcenter "NSStatusItem VisibleCC BentoBox-0" -int 1
  defaults write com.apple.controlcenter "NSStatusItem VisibleCC Clock" -int 1
  defaults write com.apple.controlcenter "NSStatusItem VisibleCC NowPlaying" -int 1
  defaults write com.apple.controlcenter "NSStatusItem VisibleCC WiFi" -int 1
  defaults write com.apple.controlcenter AutoHideMenuBarOption -int 3
  defaults write com.apple.controlcenter RemoteLiveActivitiesEnabled -int 0
  defaults write com.apple.controlcenter ShowLiveActivitiesAtLockScreen -int 0
  defaults -currentHost write com.apple.controlcenter BatteryShowPercentage -bool true
  defaults write com.apple.menuextra.clock ShowAMPM -bool true
  defaults write com.apple.menuextra.clock ShowDate -int 0
  defaults write com.apple.menuextra.clock ShowDayOfWeek -bool true
  defaults write com.apple.menuextra.clock ShowSeconds -bool false

  # text input
  defaults write -g NSAutomaticCapitalizationEnabled -bool false
  defaults write -g NSAutomaticDashSubstitutionEnabled -bool false
  defaults write -g NSAutomaticPeriodSubstitutionEnabled -bool false
  defaults write -g NSAutomaticQuoteSubstitutionEnabled -bool false
  defaults write -g NSAutomaticSpellingCorrectionEnabled -bool false
  defaults write -g shouldShowRSVPDataDetectors -int 0

  # dock
  defaults write com.apple.dock autohide -bool false
  defaults write com.apple.dock expose-group-apps -bool false
  defaults write com.apple.dock largesize -int 16
  defaults write com.apple.dock magnification -bool false
  defaults write com.apple.dock orientation -string bottom
  defaults write com.apple.dock show-process-indicators -bool true
  defaults write com.apple.dock show-recents -bool false
  defaults write com.apple.dock showhidden -bool true
  defaults write com.apple.dock static-only -bool false
  defaults write com.apple.dock tilesize -int 28
  defaults write com.apple.dock wvous-br-corner -int 1
  defaults write com.apple.dock wvous-br-modifier -int 0
  defaults write com.apple.dock wvous-tr-corner -int 1
  defaults write com.apple.dock persistent-apps -array

  local app
  for app in "${apps[@]}"; do
    defaults write com.apple.dock persistent-apps -array-add \
      "<dict><key>tile-data</key><dict><key>file-data</key><dict><key>_CFURLString</key><string>$app</string><key>_CFURLStringType</key><integer>0</integer></dict></dict></dict>"
  done

  # finder
  defaults write -g AppleShowAllExtensions -bool true
  defaults write com.apple.finder FXDefaultSearchScope -string SCcf
  defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false
  defaults write com.apple.finder FXInfoPanesExpanded -dict-add General -bool true OpenWith -bool true Privileges -bool true
  defaults write com.apple.finder FXPreferredViewStyle -string Nlsv
  defaults write com.apple.finder NewWindowTarget -string PfHm
  defaults write com.apple.finder OpenWindowForNewRemovableDisk -bool true
  defaults write com.apple.finder QuitMenuItem -bool true
  defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool true
  defaults write com.apple.finder ShowHardDrivesOnDesktop -bool false
  defaults write com.apple.finder ShowMountedServersOnDesktop -bool false
  defaults write com.apple.finder ShowPathbar -bool true
  defaults write com.apple.finder ShowPreviewPane -bool false
  defaults write com.apple.finder ShowRemovableMediaOnDesktop -bool false
  defaults write com.apple.finder ShowSidebar -bool true
  defaults write com.apple.finder ShowStatusBar -bool true
  defaults write com.apple.finder _FXShowPosixPathInTitle -bool true
  defaults write com.apple.finder _FXSortFoldersFirst -bool true

  # documents and save panels
  defaults write -g NSDocumentSaveNewDocumentsToCloud -bool false
  defaults write -g NSNavPanelExpandedStateForSaveMode -bool true
  defaults write -g NSNavPanelExpandedStateForSaveMode2 -bool true
  defaults write -g NSNavPanelFileLastListModeForOpenModeKey -int 2
  defaults write -g NSNavPanelFileListModeForOpenMode2 -int 2
  defaults write -g NavPanelFileListModeForOpenMode -int 2
  defaults write -g PKOrderManagementDisabled -int 1

  # system
  defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
  defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

  # security
  printf 'auth       optional       /opt/homebrew/lib/pam/pam_reattach.so\nauth       sufficient     pam_tid.so\n' |
    sudo tee /etc/pam.d/sudo_local >/dev/null

  # power
  sudo pmset -a sleep 0 displaysleep 10 disksleep 10 womp 0
  sudo systemsetup -setallowpowerbuttontosleepcomputer off >/dev/null 2>&1 || true
  sudo nvram StartupMute=%01

  killall Dock Finder SystemUIServer ControlCenter 2>/dev/null || true
  /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
}
