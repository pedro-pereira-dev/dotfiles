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
  defaults write -g ApplePressAndHoldEnabled -bool false     # holding a letter repeats it instead of showing accent choices
  defaults write -g InitialKeyRepeat -int 15                 # starts repeating after about 15 * n ms, accepts free integer
  defaults write -g KeyRepeat -int 2                         # repeats about every 15 * n ms while held, accepts free integer
  defaults write -g com.apple.keyboard.fnState -bool false   # media keys work by default; hold fn for f1-f12
  defaults write com.apple.HIToolbox AppleFnUsageType -int 0 # pressing fn/globe alone does nothing

  # mouse
  defaults write -g AppleEnableSwipeNavigateWithScrolls -bool true                     # mouse swipes go back or forward in apps
  defaults write -g AppleScrollerPagingBehavior -bool true                             # clicking the scroll bar jumps to that spot
  defaults write -g com.apple.mouse.doubleClickThreshold -float 0.15                   # allows a shorter pause between double-clicks
  defaults write -g com.apple.mouse.scaling -float 1.5                                 # moves the pointer faster
  defaults write -g com.apple.scrollwheel.scaling -float 1.7                           # scrolls faster with the mouse wheel
  defaults write -g com.apple.swipescrolldirection -bool false                         # uses traditional scrolling direction
  defaults write com.apple.AppleMultitouchMouse MouseButtonDivision -int 55            # sets the right-click boundary in two-button mode
  defaults write com.apple.AppleMultitouchMouse MouseButtonMode -string OneButton      # mouse clicks act as left-clicks only
  defaults write com.apple.AppleMultitouchMouse MouseHorizontalScroll -int 1           # enables side-to-side scrolling
  defaults write com.apple.AppleMultitouchMouse MouseMomentumScroll -int 0             # scrolling stops when the swipe ends
  defaults write com.apple.AppleMultitouchMouse MouseOneFingerDoubleTapGesture -int 0  # single-finger double-tap does not zoom
  defaults write com.apple.AppleMultitouchMouse MouseTwoFingerDoubleTapGesture -int 0  # two-finger double-tap does nothing
  defaults write com.apple.AppleMultitouchMouse MouseTwoFingerHorizSwipeGesture -int 2 # two-finger side swipes switch full-screen apps
  defaults write com.apple.AppleMultitouchMouse MouseVerticalScroll -int 1             # enables up-and-down scrolling

  # trackpad
  defaults write -g com.apple.trackpad.forceClick -bool false # pressing harder does not trigger force-click actions
  defaults write -g com.apple.trackpad.scaling -float 3.0     # moves the pointer faster with the trackpad
  defaults write -g com.apple.trackpad.scrolling -int 1       # enables trackpad scrolling

  local domain
  for domain in com.apple.driver.AppleBluetoothMultitouch.trackpad com.apple.AppleMultitouchTrackpad; do
    defaults write "$domain" ActuateDetents -bool false                        # turns off haptic clicks
    defaults write "$domain" Clicking -bool true                               # tapping the trackpad clicks
    defaults write "$domain" DragLock -bool false                              # ends a drag when you lift your finger
    defaults write "$domain" Dragging -bool false                              # turns off tap-and-drag
    defaults write "$domain" FirstClickThreshold -int 1                        # uses medium pressure for a normal click
    defaults write "$domain" ForceSuppressed -bool true                        # turns off force-click actions
    defaults write "$domain" SecondClickThreshold -int 1                       # sets force-click pressure (currently disabled)
    defaults write "$domain" TrackpadCornerSecondaryClick -int 0               # pressing a corner does not right-click
    defaults write "$domain" TrackpadFiveFingerPinchGesture -int 0             # five-finger pinch does nothing
    defaults write "$domain" TrackpadFourFingerHorizSwipeGesture -int 0        # four-finger side swipes do nothing
    defaults write "$domain" TrackpadFourFingerPinchGesture -int 0             # four-finger pinch does nothing
    defaults write "$domain" TrackpadFourFingerVertSwipeGesture -int 0         # four-finger up-and-down swipes do nothing
    defaults write "$domain" TrackpadHandResting -int 1                        # ignores palm contact while typing
    defaults write "$domain" TrackpadHorizScroll -int 1                        # enables side-to-side scrolling
    defaults write "$domain" TrackpadMomentumScroll -bool false                # scrolling stops when you lift your fingers
    defaults write "$domain" TrackpadPinch -bool true                          # pinching zooms in and out
    defaults write "$domain" TrackpadRightClick -bool true                     # a two-finger click opens the context menu
    defaults write "$domain" TrackpadRotate -bool false                        # two-finger rotation does nothing
    defaults write "$domain" TrackpadScroll -int 1                             # enables up-and-down scrolling
    defaults write "$domain" TrackpadThreeFingerDrag -bool false               # three-finger dragging is off
    defaults write "$domain" TrackpadThreeFingerHorizSwipeGesture -int 0       # three-finger side swipes do nothing
    defaults write "$domain" TrackpadThreeFingerTapGesture -int 0              # three-finger tapping does nothing
    defaults write "$domain" TrackpadThreeFingerVertSwipeGesture -int 0        # three-finger up-and-down swipes do nothing
    defaults write "$domain" TrackpadTwoFingerDoubleTapGesture -bool false     # two-finger double-tap does not zoom
    defaults write "$domain" TrackpadTwoFingerFromRightEdgeSwipeGesture -int 0 # swiping in from the right edge does nothing
    defaults write "$domain" USBMouseStopsTrackpad -int 1                      # turns off the trackpad when a usb mouse is connected
  done

  # mission control and gestures
  defaults write -g com.apple.springing.delay -float 0.5                       # sets the folder hover delay if spring-loading is enabled
  defaults write -g com.apple.springing.enabled -bool false                    # dragging onto a folder does not open it
  defaults write com.apple.dock enterMissionControlByTopWindowDrag -bool false # dragging a window to the top does not open mission control
  defaults write com.apple.dock mru-spaces -bool false                         # spaces stay in place instead of reordering by recent use
  defaults write com.apple.dock showDesktopGestureEnabled -bool false          # the gesture for showing the desktop is off
  defaults write com.apple.dock showMissionControlGestureEnabled -bool false   # the gesture for mission control is off

  # window management
  defaults write -g AppleSpacesSwitchOnActivate -bool false                           # opening an app does not jump to its space
  defaults write -g AppleWindowTabbingMode -string manual                             # windows stay separate unless you choose to use tabs
  defaults write com.apple.WindowManager AppWindowGroupingBehavior -bool true         # shows all windows in an app group together
  defaults write com.apple.WindowManager AutoHide -bool true                          # hides recent apps when the stage manager strip is inactive
  defaults write com.apple.WindowManager EnableStandardClickToShowDesktop -bool false # clicking the wallpaper does not hide open windows
  defaults write com.apple.WindowManager EnableTiledWindowMargins -bool false         # removes gaps around tiled windows
  defaults write com.apple.WindowManager EnableTilingByEdgeDrag -bool false           # dragging a window to a side does not tile it
  defaults write com.apple.WindowManager EnableTilingOptionAccelerator -bool false    # holding option while dragging does not tile windows
  defaults write com.apple.WindowManager EnableTopTilingByEdgeDrag -bool false        # dragging a window to the top does not tile it
  defaults write com.apple.WindowManager HideDesktop -bool true                       # hides desktop items while stage manager is active
  defaults write com.apple.WindowManager StageManagerHideWidgets -bool true           # hides widgets while stage manager is active
  defaults write com.apple.WindowManager StandardHideDesktopIcons -bool true          # hides icons on the desktop
  defaults write com.apple.WindowManager StandardHideWidgets -bool true               # hides widgets on the desktop
  defaults write com.apple.spaces spans-displays -bool false                          # each display can use its own spaces

  # appearance
  defaults write -g AppleAccentColor -int 4                      # colors buttons and highlights blue
  defaults write -g AppleActionOnDoubleClick -string None        # double-clicking a window title bar does nothing
  defaults write -g AppleAquaColorVariant -int 1                 # uses blue controls and highlights
  defaults write -g AppleFontSmoothing -int 2                    # smooths the edges of on-screen text
  defaults write -g AppleIconAppearanceTheme -string RegularDark # uses the opaque dark style for icons
  defaults write -g AppleInterfaceStyle -string Dark             # uses dark mode
  defaults write -g AppleMenuBarVisibleInFullscreen -int 1       # keeps the menu bar visible in full screen
  defaults write -g AppleReduceDesktopTinting -bool false        # lets wallpaper colors tint window backgrounds
  defaults write -g AppleShowAllFiles -bool true                 # shows hidden files
  defaults write -g AppleShowScrollBars -string Always           # keeps scroll bars visible
  defaults write -g NSGlassTintAmount -int 1                     # uses maximum tint for glass effects
  defaults write -g NSTableViewDefaultSizeMode -int 3            # uses large rows and sidebar icons

  # animations
  defaults write -g NSAutomaticWindowAnimationsEnabled -bool false   # opens and closes windows without animation
  defaults write -g NSWindowResizeTime -float 0.001                  # resizes windows almost instantly
  defaults write com.apple.dock expose-animation-duration -float 0.2 # shortens the mission control animation
  defaults write com.apple.dock launchanim -bool false               # stops the dock icon from bouncing when an app opens

  # screen and accessibility
  defaults write -g CGDisableCursorLocationMagnification -int 1                                 # shaking the mouse does not enlarge the pointer
  defaults write com.apple.screencapture target -string file                                    # saves screenshots to files instead of the clipboard
  defaults write com.apple.universalaccess differentiateWithoutColor -int 1 2>/dev/null || true # uses shapes as well as color to distinguish items
  defaults write com.apple.universalaccess reduceMotion -bool true 2>/dev/null || true          # reduces interface animations and motion
  defaults write com.apple.universalaccess reduceTransparency -bool false 2>/dev/null || true   # keeps translucent interface effects
  defaults write com.apple.universalaccess showToolbarButtonShapes -int 0 2>/dev/null || true   # leaves toolbar buttons without outlines
  defaults write com.apple.universalaccess showWindowTitlebarIcons -int 1 2>/dev/null || true   # shows app icons in window title bars

  # sound
  defaults write -g com.apple.sound.beep.feedback -int 1                                # plays a sound when the volume changes
  defaults write -g com.apple.sound.beep.flash -int 0                                   # does not flash the screen for alerts
  defaults write -g com.apple.sound.beep.sound -string /System/Library/Sounds/Tink.aiff # uses tink for alert sounds
  defaults write -g com.apple.sound.uiaudio.enabled -int 0                              # turns off interface sound effects

  # menu bar and control center
  defaults -currentHost write com.apple.controlcenter BatteryShowPercentage -bool true # shows the battery percentage
  defaults write -g _HIHideMenuBar -bool false                                         # keeps the menu bar from hiding
  defaults write com.apple.controlcenter "NSStatusItem VisibleCC Battery" -int 1       # shows battery status in the menu bar
  defaults write com.apple.controlcenter "NSStatusItem VisibleCC BentoBox-0" -int 1    # shows the bentobox item in control center
  defaults write com.apple.controlcenter "NSStatusItem VisibleCC Clock" -int 1         # shows the clock in the menu bar
  defaults write com.apple.controlcenter "NSStatusItem VisibleCC NowPlaying" -int 1    # shows now playing in the menu bar
  defaults write com.apple.controlcenter "NSStatusItem VisibleCC WiFi" -int 1          # shows wi-fi status in the menu bar
  defaults write com.apple.controlcenter AutoHideMenuBarOption -int 3                  # never hides the menu bar
  defaults write com.apple.controlcenter RemoteLiveActivitiesEnabled -int 0            # hides remote live activities
  defaults write com.apple.controlcenter ShowLiveActivitiesAtLockScreen -int 0         # hides live activities on the lock screen
  defaults write com.apple.menuextra.clock ShowAMPM -bool true                         # shows am or pm beside the time
  defaults write com.apple.menuextra.clock ShowDate -int 0                             # hides the date beside the time
  defaults write com.apple.menuextra.clock ShowDayOfWeek -bool true                    # shows the day of the week
  defaults write com.apple.menuextra.clock ShowSeconds -bool false                     # hides seconds from the menu bar clock

  # text input
  defaults write -g NSAutomaticCapitalizationEnabled -bool false     # does not capitalize words automatically
  defaults write -g NSAutomaticDashSubstitutionEnabled -bool false   # does not replace double hyphens with a dash
  defaults write -g NSAutomaticPeriodSubstitutionEnabled -bool false # does not add a period after two spaces
  defaults write -g NSAutomaticQuoteSubstitutionEnabled -bool false  # does not replace straight quotes with curly quotes
  defaults write -g NSAutomaticSpellingCorrectionEnabled -bool false # does not correct spelling automatically
  defaults write -g shouldShowRSVPDataDetectors -int 0               # hides detected event and contact suggestions

  # dock
  defaults write com.apple.dock autohide -bool false               # keeps the dock visible
  defaults write com.apple.dock expose-group-apps -bool false      # shows each window separately in mission control
  defaults write com.apple.dock largesize -int 16                  # sets the icon size used if dock magnification is enabled
  defaults write com.apple.dock magnification -bool false          # does not enlarge dock icons when you hover
  defaults write com.apple.dock orientation -string bottom         # keeps the dock at the bottom of the screen
  defaults write com.apple.dock persistent-apps -array             # clears pinned dock apps before rebuilding the list
  defaults write com.apple.dock show-process-indicators -bool true # shows a dot under open apps
  defaults write com.apple.dock show-recents -bool false           # hides recently used apps from the dock
  defaults write com.apple.dock showhidden -bool true              # dims dock icons for hidden apps
  defaults write com.apple.dock static-only -bool false            # keeps pinned apps and running apps in the dock
  defaults write com.apple.dock tilesize -int 28                   # sets the dock icon size
  defaults write com.apple.dock wvous-br-corner -int 1             # moves the pointer to the bottom-right corner to open mission control
  defaults write com.apple.dock wvous-br-modifier -int 0           # requires no key for the bottom-right hot corner
  defaults write com.apple.dock wvous-tr-corner -int 1             # moves the pointer to the top-right corner to open mission control

  # adds an app to the dock
  local app
  for app in "${apps[@]}"; do
    defaults write com.apple.dock persistent-apps -array-add \
      "<dict><key>tile-data</key><dict><key>file-data</key><dict><key>_CFURLString</key><string>$app</string><key>_CFURLStringType</key><integer>0</integer></dict></dict></dict>"
  done

  # finder
  defaults write -g AppleShowAllExtensions -bool true                                                                        # shows file extensions
  defaults write com.apple.finder FXDefaultSearchScope -string SCcf                                                          # searches the current folder by default
  defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false                                                 # does not warn before changing a file extension
  defaults write com.apple.finder FXInfoPanesExpanded -dict-add General -bool true OpenWith -bool true Privileges -bool true # opens finder info sections expanded
  defaults write com.apple.finder FXPreferredViewStyle -string Nlsv                                                          # opens folders in list view
  defaults write com.apple.finder NewWindowTarget -string PfHm                                                               # opens new finder windows to your home folder
  defaults write com.apple.finder OpenWindowForNewRemovableDisk -bool true                                                   # opens a finder window when a removable disk is connected
  defaults write com.apple.finder QuitMenuItem -bool true                                                                    # adds quit to the finder menu
  defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool false                                                # hides external drives on the desktop
  defaults write com.apple.finder ShowHardDrivesOnDesktop -bool false                                                        # hides internal drives from the desktop
  defaults write com.apple.finder ShowMountedServersOnDesktop -bool false                                                    # hides connected servers from the desktop
  defaults write com.apple.finder ShowPathbar -bool true                                                                     # shows the current folder path in finder
  defaults write com.apple.finder ShowPreviewPane -bool false                                                                # hides the file preview pane
  defaults write com.apple.finder ShowRemovableMediaOnDesktop -bool false                                                    # keeps removable disks off the desktop
  defaults write com.apple.finder ShowSidebar -bool true                                                                     # shows the finder sidebar
  defaults write com.apple.finder ShowStatusBar -bool true                                                                   # shows item counts and free space in finder
  defaults write com.apple.finder _FXShowPosixPathInTitle -bool true                                                         # shows the full file path in finder window titles
  defaults write com.apple.finder _FXSortFoldersFirst -bool true                                                             # lists folders before files

  # documents and save panels
  defaults write -g NSDocumentSaveNewDocumentsToCloud -bool false   # saves new documents on this mac, not icloud
  defaults write -g NSNavPanelExpandedStateForSaveMode -bool true   # opens save dialogs expanded
  defaults write -g NSNavPanelExpandedStateForSaveMode2 -bool true  # opens save dialogs expanded
  defaults write -g NSNavPanelFileLastListModeForOpenModeKey -int 2 # opens file dialogs in list view
  defaults write -g NSNavPanelFileListModeForOpenMode2 -int 2       # opens file dialogs in list view
  defaults write -g NavPanelFileListModeForOpenMode -int 2          # shows files as a list in open dialogs
  defaults write -g PKOrderManagementDisabled -int 1                # turns off wallet order tracking

  # system
  defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true # prevents .ds_store files on network drives
  defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true     # prevents .ds_store files on usb drives

  # uses sudo touch id
  local sudo_local=$'auth       optional       /opt/homebrew/lib/pam/pam_reattach.so\nauth       sufficient     pam_tid.so'
  if ! cmp -s /etc/pam.d/sudo_local - <<<"$sudo_local"; then
    sudo tee /etc/pam.d/sudo_local <<<"$sudo_local" >/dev/null
  fi
  # keeps mac awake, turns off the display and disks after 10 minutes, and disables network wake
  local power_profiles
  power_profiles=$(pmset -g custom)
  if ! awk '
    /:$/ { profiles++ }
    $1 == "sleep" && $2 == 0 { sleep_ok++ }
    $1 == "displaysleep" && $2 == 10 { display_ok++ }
    $1 == "disksleep" && $2 == 10 { disk_ok++ }
    $1 == "womp" && $2 == 0 { wake_ok++ }
    END { exit !(profiles && sleep_ok == profiles && display_ok == profiles && disk_ok == profiles && wake_ok == profiles) }
  ' <<<"$power_profiles"; then
    sudo pmset -a sleep 0 displaysleep 10 disksleep 10 womp 0
  fi
  # disables power button sleep
  if grep -Eq '^[[:space:]]*Sleep On Power Button[[:space:]]+1[[:space:]]*$' <<<"$power_profiles"; then
    sudo systemsetup -setallowpowerbuttontosleepcomputer off >/dev/null 2>&1 || true
  fi
  # mutes the startup chime
  if [[ $(nvram StartupMute 2>/dev/null) != $'StartupMute\t%01' ]]; then
    sudo nvram StartupMute=%01
  fi

  # restarts the interface apps so they pick up the changes
  killall Dock Finder SystemUIServer ControlCenter 2>/dev/null || true
  # applies the remaining system settings
  /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
}
