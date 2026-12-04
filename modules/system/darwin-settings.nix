# https://nix-darwin.github.io/nix-darwin/manual/
{
  flake.darwinModules.darwin-settings =
    { config, ... }:
    {

      # homebrew
      homebrew.enable = true;
      homebrew.enableBashIntegration = true;
      homebrew.greedyCasks = true;
      homebrew.onActivation.autoUpdate = true;
      homebrew.onActivation.cleanup = "zap";
      homebrew.onActivation.upgrade = true;

      # security
      security.pam.services.sudo_local.enable = true;
      security.pam.services.sudo_local.reattach = true;
      security.pam.services.sudo_local.touchIdAuth = true;
      security.pam.services.sudo_local.watchIdAuth = false;

      # keyboard
      system.defaults.NSGlobalDomain."com.apple.keyboard.fnState" = false; # fn keys act as media keys
      system.defaults.NSGlobalDomain.ApplePressAndHoldEnabled = false; # disables accent press and hold
      system.defaults.NSGlobalDomain.InitialKeyRepeat = 15;
      system.defaults.NSGlobalDomain.KeyRepeat = 2;
      system.defaults.hitoolbox.AppleFnUsageType = "Do Nothing"; # fn key action
      system.keyboard.enableKeyMapping = false;
      system.keyboard.nonUS.remapTilde = false;
      system.keyboard.remapCapsLockToControl = false;
      system.keyboard.remapCapsLockToEscape = false;
      system.keyboard.swapCapsLockAndEscape = false;
      system.keyboard.swapLeftCommandAndLeftAlt = false;
      system.keyboard.swapLeftCtrlAndFn = false;
      system.keyboard.swapRightCommandAndRightOption = false;

      # mouse
      system.defaults.".GlobalPreferences"."com.apple.mouse.scaling" = 1.5; # tracking speed
      system.defaults.CustomUserPreferences."com.apple.AppleMultitouchMouse".MouseButtonDivision = 55;
      system.defaults.CustomUserPreferences."com.apple.AppleMultitouchMouse".MouseHorizontalScroll = 1;
      system.defaults.CustomUserPreferences."com.apple.AppleMultitouchMouse".MouseMomentumScroll = 1;
      system.defaults.CustomUserPreferences."com.apple.AppleMultitouchMouse".MouseOneFingerDoubleTapGesture =
        0;
      system.defaults.CustomUserPreferences."com.apple.AppleMultitouchMouse".MouseTwoFingerDoubleTapGesture =
        3;
      system.defaults.CustomUserPreferences."com.apple.AppleMultitouchMouse".MouseTwoFingerHorizSwipeGesture =
        2;
      system.defaults.CustomUserPreferences."com.apple.AppleMultitouchMouse".MouseVerticalScroll = 1;
      system.defaults.CustomUserPreferences.NSGlobalDomain."com.apple.mouse.doubleClickThreshold" =
        "0.15";
      system.defaults.CustomUserPreferences.NSGlobalDomain."com.apple.scrollwheel.scaling" = "1.7"; # scroll speed
      system.defaults.NSGlobalDomain."com.apple.swipescrolldirection" = false; # natural scrolling
      system.defaults.NSGlobalDomain.AppleEnableSwipeNavigateWithScrolls = false; # swipe to navigate
      system.defaults.NSGlobalDomain.AppleScrollerPagingBehavior = true; # clicking scrollbar jumps to page
      system.defaults.magicmouse.MouseButtonMode = "OneButton";

      # trackpad
      system.defaults.CustomUserPreferences."com.apple.AppleMultitouchTrackpad".TrackpadFiveFingerPinchGesture =
        0;
      system.defaults.CustomUserPreferences."com.apple.AppleMultitouchTrackpad".TrackpadHandResting = 1; # ignores palm while typing
      system.defaults.CustomUserPreferences."com.apple.AppleMultitouchTrackpad".TrackpadHorizScroll = 1; # horizontal scrolling
      system.defaults.CustomUserPreferences."com.apple.AppleMultitouchTrackpad".TrackpadScroll = 1; # scrolling
      system.defaults.CustomUserPreferences."com.apple.AppleMultitouchTrackpad".USBMouseStopsTrackpad =
        1; # ignores trackpad while usb mouse connected
      system.defaults.CustomUserPreferences.NSGlobalDomain."com.apple.trackpad.scrolling" = 1; # trackpad scrolling
      system.defaults.NSGlobalDomain."com.apple.trackpad.forceClick" = false; # force click
      system.defaults.NSGlobalDomain."com.apple.trackpad.scaling" = 3.0; # tracking speed
      system.defaults.trackpad.ActuateDetents = false; # haptic feedback
      system.defaults.trackpad.Clicking = true; # tap to click
      system.defaults.trackpad.DragLock = false;
      system.defaults.trackpad.Dragging = false;
      system.defaults.trackpad.FirstClickThreshold = 1;
      system.defaults.trackpad.ForceSuppressed = true; # disables force click
      system.defaults.trackpad.SecondClickThreshold = 1;
      system.defaults.trackpad.TrackpadCornerSecondaryClick = 0;
      system.defaults.trackpad.TrackpadFourFingerHorizSwipeGesture = 0;
      system.defaults.trackpad.TrackpadFourFingerPinchGesture = 0;
      system.defaults.trackpad.TrackpadFourFingerVertSwipeGesture = 0;
      system.defaults.trackpad.TrackpadMomentumScroll = false; # scroll inertia
      system.defaults.trackpad.TrackpadPinch = true; # pinch to zoom
      system.defaults.trackpad.TrackpadRightClick = true; # two finger right click
      system.defaults.trackpad.TrackpadRotate = false; # two finger rotate
      system.defaults.trackpad.TrackpadThreeFingerDrag = false;
      system.defaults.trackpad.TrackpadThreeFingerHorizSwipeGesture = 0;
      system.defaults.trackpad.TrackpadThreeFingerTapGesture = 0;
      system.defaults.trackpad.TrackpadThreeFingerVertSwipeGesture = 0;
      system.defaults.trackpad.TrackpadTwoFingerDoubleTapGesture = false; # smart zoom
      system.defaults.trackpad.TrackpadTwoFingerFromRightEdgeSwipeGesture = 0;

      # mission control and gestures
      system.defaults.CustomUserPreferences."com.apple.dock".enterMissionControlByTopWindowDrag = false; # disables mission control
      system.defaults.NSGlobalDomain."com.apple.springing.delay" = 0.5; # spring loading delay
      system.defaults.NSGlobalDomain."com.apple.springing.enabled" = false; # spring loading
      system.defaults.dock.mru-spaces = false; # rearrange spaces by recent use
      system.defaults.dock.showDesktopGestureEnabled = false;
      system.defaults.dock.showMissionControlGestureEnabled = false;

      # window management
      system.defaults.NSGlobalDomain.AppleSpacesSwitchOnActivate = false; # switch to space with app windows
      system.defaults.NSGlobalDomain.AppleWindowTabbingMode = "manual";
      system.defaults.WindowManager.AppWindowGroupingBehavior = true; # show all windows of an app at once
      system.defaults.WindowManager.AutoHide = true; # auto hide stage manager strip
      system.defaults.WindowManager.EnableStandardClickToShowDesktop = false; # click wallpaper to show desktop
      system.defaults.WindowManager.EnableTiledWindowMargins = false;
      system.defaults.WindowManager.EnableTilingByEdgeDrag = false;
      system.defaults.WindowManager.EnableTilingOptionAccelerator = false;
      system.defaults.WindowManager.EnableTopTilingByEdgeDrag = false;
      system.defaults.WindowManager.HideDesktop = true; # hide desktop items in stage manager
      system.defaults.WindowManager.StageManagerHideWidgets = true;
      system.defaults.WindowManager.StandardHideDesktopIcons = true;
      system.defaults.WindowManager.StandardHideWidgets = true;
      system.defaults.spaces.spans-displays = false; # separate spaces per display

      # appearance
      system.defaults.CustomUserPreferences.NSGlobalDomain.AppleAccentColor = 4; # blue accent color
      system.defaults.CustomUserPreferences.NSGlobalDomain.AppleActionOnDoubleClick = "None"; # title bar double click
      system.defaults.CustomUserPreferences.NSGlobalDomain.AppleAquaColorVariant = 1;
      system.defaults.CustomUserPreferences.NSGlobalDomain.AppleMenuBarVisibleInFullscreen = 1; # menu bar in fullscreen
      system.defaults.CustomUserPreferences.NSGlobalDomain.NSGlassTintAmount = 1; # liquid glass tint
      system.defaults.NSGlobalDomain.AppleFontSmoothing = 2; # font smoothing level
      system.defaults.NSGlobalDomain.AppleIconAppearanceTheme = "RegularDark";
      system.defaults.NSGlobalDomain.AppleInterfaceStyle = "Dark";
      system.defaults.NSGlobalDomain.AppleReduceDesktopTinting = false; # tints windows with wallpaper color
      system.defaults.NSGlobalDomain.AppleShowAllFiles = true; # show hidden files
      system.defaults.NSGlobalDomain.AppleShowScrollBars = "Always";
      system.defaults.NSGlobalDomain.NSTableViewDefaultSizeMode = 3; # sidebar icon size

      # animations
      system.defaults.NSGlobalDomain.NSAutomaticWindowAnimationsEnabled = false; # window open and close animations
      system.defaults.NSGlobalDomain.NSWindowResizeTime = 0.001; # faster open and save sheet animation
      system.defaults.dock.expose-animation-duration = 0.2; # mission control animation speed
      system.defaults.dock.launchanim = false; # bounce on app launch

      # screen and accessibility
      system.defaults.CustomUserPreferences."com.apple.universalaccess".differentiateWithoutColor = 1; # differentiate without color
      system.defaults.CustomUserPreferences."com.apple.universalaccess".showToolbarButtonShapes = 0;
      system.defaults.CustomUserPreferences."com.apple.universalaccess".showWindowTitlebarIcons = 1;
      system.defaults.CustomUserPreferences.NSGlobalDomain.CGDisableCursorLocationMagnification = 1; # cursor magnification
      system.defaults.screencapture.target = "file"; # screenshots saved to file
      system.defaults.universalaccess.reduceMotion = true;
      system.defaults.universalaccess.reduceTransparency = false;

      # power
      networking.wakeOnLan.enable = false;
      power.sleep.allowSleepByPowerButton = false;
      power.sleep.computer = "never";
      power.sleep.display = 10;
      power.sleep.harddisk = 10;

      # sound
      system.defaults.".GlobalPreferences"."com.apple.sound.beep.sound" =
        "/System/Library/Sounds/Tink.aiff"; # alert sound
      system.defaults.CustomUserPreferences.NSGlobalDomain."com.apple.sound.beep.flash" = 0; # flash screen on alert
      system.defaults.CustomUserPreferences.NSGlobalDomain."com.apple.sound.uiaudio.enabled" = 0; # ui sound effects
      system.defaults.NSGlobalDomain."com.apple.sound.beep.feedback" = 1; # sound feedback on volume change
      system.startup.chime = false;

      # menu bar and control center
      system.defaults.CustomUserPreferences."com.apple.controlcenter"."NSStatusItem VisibleCC Battery" =
        1;
      system.defaults.CustomUserPreferences."com.apple.controlcenter"."NSStatusItem VisibleCC BentoBox-0" =
        1;
      system.defaults.CustomUserPreferences."com.apple.controlcenter"."NSStatusItem VisibleCC Clock" = 1;
      system.defaults.CustomUserPreferences."com.apple.controlcenter"."NSStatusItem VisibleCC NowPlaying" =
        1;
      system.defaults.CustomUserPreferences."com.apple.controlcenter"."NSStatusItem VisibleCC WiFi" = 1;
      system.defaults.CustomUserPreferences."com.apple.controlcenter".AutoHideMenuBarOption = 3;
      system.defaults.CustomUserPreferences."com.apple.controlcenter".RemoteLiveActivitiesEnabled = 0;
      system.defaults.CustomUserPreferences."com.apple.controlcenter".ShowLiveActivitiesAtLockScreen = 0;
      system.defaults.NSGlobalDomain._HIHideMenuBar = false; # auto hide menu bar
      system.defaults.controlcenter.BatteryShowPercentage = true;
      system.defaults.menuExtraClock.ShowAMPM = true;
      system.defaults.menuExtraClock.ShowDate = 0; # show date when space allows
      system.defaults.menuExtraClock.ShowDayOfWeek = true;
      system.defaults.menuExtraClock.ShowSeconds = false;

      # text input
      system.defaults.CustomUserPreferences.NSGlobalDomain.shouldShowRSVPDataDetectors = 0; # data detectors
      system.defaults.NSGlobalDomain.NSAutomaticCapitalizationEnabled = false;
      system.defaults.NSGlobalDomain.NSAutomaticDashSubstitutionEnabled = false; # smart dashes
      system.defaults.NSGlobalDomain.NSAutomaticPeriodSubstitutionEnabled = false; # double space period
      system.defaults.NSGlobalDomain.NSAutomaticQuoteSubstitutionEnabled = false; # smart quotes
      system.defaults.NSGlobalDomain.NSAutomaticSpellingCorrectionEnabled = false; # spelling correction

      # dock
      system.defaults.CustomUserPreferences."com.apple.dock".wvous-br-modifier = 0; # bottom right hot corner modifier
      system.defaults.dock.autohide = false;
      system.defaults.dock.expose-group-apps = false;
      system.defaults.dock.largesize = 16; # magnified icon size
      system.defaults.dock.magnification = false;
      system.defaults.dock.orientation = "bottom";
      system.defaults.dock.show-process-indicators = true; # dots under open apps
      system.defaults.dock.show-recents = false;
      system.defaults.dock.showhidden = true; # translucent hidden apps
      system.defaults.dock.static-only = false; # show only open apps
      system.defaults.dock.tilesize = 28;
      system.defaults.dock.wvous-br-corner = 1; # bottom right hot corner
      system.defaults.dock.wvous-tr-corner = 1; # top right hot corner
      system.defaults.dock.persistent-apps = [
        "/Users/${config.system.primaryUser}/Applications/Home Manager Apps/Alacritty.app"
        "/Users/${config.system.primaryUser}/Applications/Home Manager Apps/Google Chrome.app"
        "/Applications/Microsoft Teams.app"
        "/Applications/Microsoft Outlook.app"
      ];

      # finder
      system.defaults.CustomUserPreferences."com.apple.finder".FXDefaultSearchScope = "SCcf"; # search current folder
      system.defaults.CustomUserPreferences."com.apple.finder".FXInfoPanesExpanded.General = true;
      system.defaults.CustomUserPreferences."com.apple.finder".FXInfoPanesExpanded.OpenWith = true;
      system.defaults.CustomUserPreferences."com.apple.finder".FXInfoPanesExpanded.Privileges = true;
      system.defaults.CustomUserPreferences."com.apple.finder".OpenWindowForNewRemovableDisk = true;
      system.defaults.CustomUserPreferences."com.apple.finder".ShowPreviewPane = false;
      system.defaults.CustomUserPreferences."com.apple.finder".ShowSidebar = true;
      system.defaults.NSGlobalDomain.AppleShowAllExtensions = true; # show file extensions
      system.defaults.finder.FXEnableExtensionChangeWarning = false; # warns on extension change
      system.defaults.finder.FXPreferredViewStyle = "Nlsv"; # list view
      system.defaults.finder.NewWindowTarget = "Home";
      system.defaults.finder.QuitMenuItem = true;
      system.defaults.finder.ShowExternalHardDrivesOnDesktop = true;
      system.defaults.finder.ShowHardDrivesOnDesktop = false;
      system.defaults.finder.ShowMountedServersOnDesktop = false;
      system.defaults.finder.ShowPathbar = true;
      system.defaults.finder.ShowRemovableMediaOnDesktop = false;
      system.defaults.finder.ShowStatusBar = true;
      system.defaults.finder._FXShowPosixPathInTitle = true; # full path in window title
      system.defaults.finder._FXSortFoldersFirst = true; # folders first when sorting by name

      # documents and save panels
      system.defaults.CustomUserPreferences.NSGlobalDomain.NSNavPanelFileLastListModeForOpenModeKey = 2;
      system.defaults.CustomUserPreferences.NSGlobalDomain.NSNavPanelFileListModeForOpenMode2 = 2;
      system.defaults.CustomUserPreferences.NSGlobalDomain.NavPanelFileListModeForOpenMode = 2;
      system.defaults.CustomUserPreferences.NSGlobalDomain.PKOrderManagementDisabled = 1; # apple pay order management
      system.defaults.NSGlobalDomain.NSDocumentSaveNewDocumentsToCloud = false; # save new documents to icloud
      system.defaults.NSGlobalDomain.NSNavPanelExpandedStateForSaveMode = true; # expanded save panel
      system.defaults.NSGlobalDomain.NSNavPanelExpandedStateForSaveMode2 = true; # expanded save panel

      # system
      system.defaults.desktopservices.DSDontWriteNetworkStores = true; # no .DS_Store on network drives
      system.defaults.desktopservices.DSDontWriteUSBStores = true; # no .DS_Store on usb drives

      # system activation on nix activation
      system.activationScripts.postActivation.text = ''
        sudo -u ${config.system.primaryUser} /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
      '';
    };
}
