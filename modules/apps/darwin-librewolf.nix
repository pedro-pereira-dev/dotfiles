{
  flake.darwinModules.darwin-librewolf =
    { config, ... }:
    {
      home-manager.users.${config.system.primaryUser}.programs.librewolf = {
        enable = true;
        policies.ExtensionSettings."authenticator@mymindstorm" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/auth-helper/latest.xpi";
          installation_mode = "normal_installed";
        };
      };
    };
}
