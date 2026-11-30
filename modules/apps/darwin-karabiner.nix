{
  flake.darwinModules.darwin-karabiner =
    { config, ... }:
    let
      user = config.system.primaryUser;
    in
    {
      homebrew.casks = [ "karabiner-elements" ];
      home-manager.users.${user} =
        { config, lib, ... }:
        {
          home.activation.karabinerConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
            run mkdir -p "$HOME/.config/karabiner"
            run rm -f "$HOME/.config/karabiner/karabiner.json"
            run install -m 644 "${../../dotfiles/karabiner/karabiner.json}" "$HOME/.config/karabiner/karabiner.json"
          '';
        };
    };
}
