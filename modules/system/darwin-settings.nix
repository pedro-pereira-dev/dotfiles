# https://nix-darwin.github.io/nix-darwin/manual/
{
  flake.darwinModules.darwin-settings = {
    homebrew.enable = true;
    homebrew.enableBashIntegration = true;
    homebrew.greedyCasks = true;
    homebrew.onActivation.autoUpdate = true;
    homebrew.onActivation.cleanup = "zap";
    homebrew.onActivation.upgrade = true;

    security.pam.services.sudo_local.reattach = true;
    security.pam.services.sudo_local.touchIdAuth = true;

    system.defaults.NSGlobalDomain."com.apple.keyboard.fnState" = false; # fn keys act as media keys
    system.defaults.NSGlobalDomain.ApplePressAndHoldEnabled = false;
    system.defaults.NSGlobalDomain.InitialKeyRepeat = 15;
    system.defaults.NSGlobalDomain.KeyRepeat = 2;
    system.defaults.NSGlobalDomain.NSAutomaticCapitalizationEnabled = false;
    system.defaults.NSGlobalDomain.NSAutomaticPeriodSubstitutionEnabled = false;
    system.defaults.hitoolbox.AppleFnUsageType = "Do Nothing";

    system.defaults.CustomUserPreferences.NSGlobalDomain."com.apple.mouse.doubleClickThreshold" = "0.15";
    system.defaults.CustomUserPreferences.NSGlobalDomain."com.apple.mouse.scaling" = "1.5";
    system.defaults.CustomUserPreferences.NSGlobalDomain."com.apple.scrollwheel.scaling" = "1.7";
    system.defaults.CustomUserPreferences.NSGlobalDomain."com.apple.trackpad.scrolling" = 1;
    system.defaults.CustomUserPreferences.NSGlobalDomain.CGDisableCursorLocationMagnification = 1;
    system.defaults.NSGlobalDomain."com.apple.trackpad.forceClick" = false;
    system.defaults.NSGlobalDomain."com.apple.trackpad.scaling" = 3.0;
    system.defaults.NSGlobalDomain.AppleEnableSwipeNavigateWithScrolls = false;
    system.defaults.trackpad.ActuateDetents = false;
    system.defaults.trackpad.Clicking = true;
    system.defaults.trackpad.FirstClickThreshold = 1;
    system.defaults.trackpad.ForceSuppressed = true;
    system.defaults.trackpad.SecondClickThreshold = 1;
    system.defaults.trackpad.TrackpadCornerSecondaryClick = 0;
    system.defaults.trackpad.TrackpadFourFingerHorizSwipeGesture = 0;
    system.defaults.trackpad.TrackpadFourFingerPinchGesture = 0;
    system.defaults.trackpad.TrackpadFourFingerVertSwipeGesture = 0;
    system.defaults.trackpad.TrackpadMomentumScroll = false;
    system.defaults.trackpad.TrackpadPinch = true;
    system.defaults.trackpad.TrackpadRightClick = true;
    system.defaults.trackpad.TrackpadRotate = false;
    system.defaults.trackpad.TrackpadThreeFingerDrag = false;
    system.defaults.trackpad.TrackpadThreeFingerHorizSwipeGesture = 0;
    system.defaults.trackpad.TrackpadThreeFingerTapGesture = 0;
    system.defaults.trackpad.TrackpadThreeFingerVertSwipeGesture = 0;
    system.defaults.trackpad.TrackpadTwoFingerDoubleTapGesture = false;
    system.defaults.trackpad.TrackpadTwoFingerFromRightEdgeSwipeGesture = 0;

    power.sleep.allowSleepByPowerButton = false;
    power.sleep.computer = "never";
    power.sleep.display = 10;
    power.sleep.harddisk = 10;

    system.defaults.CustomUserPreferences."com.apple.screensaver".askForPassword = 0;
    system.defaults.CustomUserPreferences."com.apple.universalaccess".differentiateWithoutColor = true;
    system.defaults.CustomUserPreferences.NSGlobalDomain.AppleAccentColor = 4; # blue as accent color
    system.defaults.CustomUserPreferences.NSGlobalDomain.AppleActionOnDoubleClick = "None";
    system.defaults.CustomUserPreferences.NSGlobalDomain.AppleWindowTabbingMode = "manual";
    system.defaults.CustomUserPreferences.NSGlobalDomain.NSGlassTintAmount = 1;
    system.defaults.NSGlobalDomain."com.apple.springing.delay" = 0.5;
    system.defaults.NSGlobalDomain."com.apple.springing.enabled" = false;
    system.defaults.NSGlobalDomain."com.apple.swipescrolldirection" = false;
    system.defaults.NSGlobalDomain.AppleFontSmoothing = 2;
    system.defaults.NSGlobalDomain.AppleIconAppearanceTheme = "RegularDark";
    system.defaults.NSGlobalDomain.AppleInterfaceStyle = "Dark";
    system.defaults.NSGlobalDomain.AppleReduceDesktopTinting = false;
    system.defaults.NSGlobalDomain.AppleScrollerPagingBehavior = true; # clicks scrollbar to jump to page
    system.defaults.NSGlobalDomain.AppleShowAllExtensions = true;
    system.defaults.NSGlobalDomain.AppleShowAllFiles = true;
    system.defaults.NSGlobalDomain.AppleShowScrollBars = "Always";
    system.defaults.NSGlobalDomain.AppleSpacesSwitchOnActivate = false;
    system.defaults.NSGlobalDomain.NSTableViewDefaultSizeMode = 3;
    system.defaults.WindowManager.AppWindowGroupingBehavior = true;
    system.defaults.WindowManager.AutoHide = true;
    system.defaults.WindowManager.EnableStandardClickToShowDesktop = false;
    system.defaults.WindowManager.EnableTiledWindowMargins = false;
    system.defaults.WindowManager.EnableTilingByEdgeDrag = false;
    system.defaults.WindowManager.EnableTilingOptionAccelerator = false;
    system.defaults.WindowManager.EnableTopTilingByEdgeDrag = false;
    system.defaults.WindowManager.HideDesktop = true;
    system.defaults.WindowManager.StageManagerHideWidgets = true;
    system.defaults.WindowManager.StandardHideDesktopIcons = true;
    system.defaults.WindowManager.StandardHideWidgets = true;
    system.defaults.screencapture.target = "file";
    system.defaults.spaces.spans-displays = false;
    system.defaults.universalaccess.reduceMotion = true;
    system.defaults.universalaccess.reduceTransparency = false;

    system.defaults.NSGlobalDomain._HIHideMenuBar = false;
    system.defaults.controlcenter.BatteryShowPercentage = true;
    system.defaults.menuExtraClock.ShowAMPM = true;
    system.defaults.menuExtraClock.ShowDate = 0;
    system.defaults.menuExtraClock.ShowDayOfWeek = true;
    system.defaults.menuExtraClock.ShowSeconds = false;

    system.defaults.CustomUserPreferences.NSGlobalDomain."com.apple.sound.beep.flash" = 0;
    system.defaults.CustomUserPreferences.NSGlobalDomain."com.apple.sound.beep.sound" = "/System/Library/Sounds/Tink.aiff";
    system.defaults.CustomUserPreferences.NSGlobalDomain."com.apple.sound.uiaudio.enabled" = 0;
    system.defaults.NSGlobalDomain."com.apple.sound.beep.feedback" = 1;

    system.defaults.CustomUserPreferences."com.apple.desktopservices".DSDontWriteNetworkStores = true;
    system.defaults.CustomUserPreferences."com.apple.desktopservices".DSDontWriteUSBStores = true;

    system.defaults.CustomUserPreferences."com.apple.dock".enterMissionControlByTopWindowDrag = false; # disables mission control
    system.defaults.dock.autohide = false;
    system.defaults.dock.expose-animation-duration = 0.2;
    system.defaults.dock.expose-group-apps = false;
    system.defaults.dock.largesize = 16;
    system.defaults.dock.launchanim = false;
    system.defaults.dock.magnification = false;
    system.defaults.dock.mru-spaces = false;
    system.defaults.dock.orientation = "bottom";
    system.defaults.dock.persistent-apps = [
      "/Applications/Nix Apps/Alacritty.app"
      "/Applications/Firefox.app"
      "/Applications/Microsoft Teams.app"
      "/Applications/Microsoft Outlook.app"
    ];
    system.defaults.dock.show-process-indicators = true;
    system.defaults.dock.show-recents = false;
    system.defaults.dock.showDesktopGestureEnabled = false;
    system.defaults.dock.showMissionControlGestureEnabled = false;
    system.defaults.dock.showhidden = true;
    system.defaults.dock.static-only = false;
    system.defaults.dock.tilesize = 28;
    system.defaults.dock.wvous-br-corner = 1;
    system.defaults.dock.wvous-tr-corner = 1;

    system.defaults.CustomUserPreferences."com.apple.finder".FXDefaultSearchScope = "SCcf";
    system.defaults.CustomUserPreferences."com.apple.finder".FXInfoPanesExpanded.General = true;
    system.defaults.CustomUserPreferences."com.apple.finder".FXInfoPanesExpanded.OpenWith = true;
    system.defaults.CustomUserPreferences."com.apple.finder".FXInfoPanesExpanded.Privileges = true;
    system.defaults.CustomUserPreferences."com.apple.finder".OpenWindowForNewRemovableDisk = true;
    system.defaults.CustomUserPreferences."com.apple.finder".ShowPreviewPane = false;
    system.defaults.CustomUserPreferences."com.apple.finder"._FXSortFoldersFirst = true;
    system.defaults.finder.AppleShowAllExtensions = true;
    system.defaults.finder.FXEnableExtensionChangeWarning = false;
    system.defaults.finder.FXPreferredViewStyle = "Nlsv";
    system.defaults.finder.NewWindowTarget = "Home";
    system.defaults.finder.QuitMenuItem = true;
    system.defaults.finder.ShowExternalHardDrivesOnDesktop = true;
    system.defaults.finder.ShowHardDrivesOnDesktop = false;
    system.defaults.finder.ShowMountedServersOnDesktop = false;
    system.defaults.finder.ShowPathbar = true;
    system.defaults.finder.ShowRemovableMediaOnDesktop = false;
    system.defaults.finder.ShowStatusBar = true;
    system.defaults.finder._FXShowPosixPathInTitle = true;

    system.activationScripts.postActivation.text = ''
      # activates settings after nix activation
      sudo -u "$(stat -f %Su /dev/console)" /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
    '';
  };
}
