# https://nix-community.github.io/home-manager/options/home-manager/programs/librewolf.html
let
  defaultProfile = "Default Profile";
in
{
  flake.darwinModules.darwin-librewolf =
    { config, lib, ... }:
    {
      home-manager.users.${config.system.primaryUser} = {
        home.file."Library/Application Support/LibreWolf/profiles.ini".force = true;

        programs.librewolf.enable = true;
        programs.librewolf.languagePacks = [
          "en-US"
          "pt-PT"
        ];

        programs.librewolf.profiles.${defaultProfile} = {
          name = defaultProfile;
          id = 0;
          isDefault = true;

          # dark mode
          settings."privacy.fingerprintingProtection" = true;
          settings."privacy.fingerprintingProtection.overrides" = "+AllTargets,-CSSPrefersColorScheme";
          settings."privacy.resistFingerprinting" = false;

          settings."browser.download.always_ask_before_handling_new_types" = true;
          settings."browser.tabs.dragDrop.createGroup.enabled" = false;
          settings."browser.translations.neverTranslateLanguages" = "pt";
          settings."browser.warnOnQuitShortcut" = false;

          bookmarks.force = true;
          bookmarks.settings = [
            {
              name = "Bookmarks Toolbar";
              toolbar = true;
              bookmarks = [
                {
                  name = "Hotmail";
                  url = "https://hotmail.com";
                }
                {
                  name = "Gmail";
                  url = "https://gmail.com";
                }
                {
                  name = "WhatsApp";
                  url = "https://web.whatsapp.com/";
                }
                {
                  name = "YouTube";
                  url = "https://youtube.com";
                }
                {
                  name = "Reddit";
                  url = "https://reddit.com";
                }
                {
                  name = "LinkedIn";
                  url = "https://linkedin.com";
                }
              ];
            }
            "separator"
          ];
        };

        programs.librewolf.policies.ExtensionSettings = {
          "*".installation_mode = "blocked";
          "authenticator@mymindstorm" = {
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/auth-helper/latest.xpi";
            installation_mode = "normal_installed";
          };
          "uBlock0@raymondhill.net" = {
            default_area = "menupanel";
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
            installation_mode = "force_installed";
            updates_disabled = true;
          };
          "{bcf9bb24-1417-4c9e-b901-1ffa328ba873}" = {
            install_url = "https://addons.mozilla.org/firefox/downloads/file/3913597/matte_black_theme-2022.2.23.xpi";
            installation_mode = "force_installed";
            updates_disabled = true;
          };
        };
      };
    };
}
