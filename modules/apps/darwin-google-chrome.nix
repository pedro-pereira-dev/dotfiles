{
  flake.darwinModules.darwin-google-chrome =
    { config, pkgs, ... }:
    {
      home-manager.users.${config.system.primaryUser}.home.packages = [ pkgs.google-chrome ];
    };
}
