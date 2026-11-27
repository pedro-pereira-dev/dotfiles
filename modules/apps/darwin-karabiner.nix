{
  flake.darwinModules.darwin-karabiner =
    { config, ... }:
    let
      user = config.system.primaryUser;
    in
    {
      homebrew.casks = [ "karabiner-elements" ];
      home-manager.users.${user} =
        {
          xdg.configFile."karabiner/karabiner.json" = {
            force = true;
            source = ../../dotfiles/karabiner/karabiner.json;
          };
        };
    };
}
