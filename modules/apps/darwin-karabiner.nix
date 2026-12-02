{
  flake.darwinModules.darwin-karabiner =
    { config, ... }:
    {
      home-manager.users.${config.system.primaryUser} =
        { lib, ... }:
        {
          home.activation.karabiner-config = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
            run mkdir -p "$HOME/.config/karabiner"
            run install -m 644 "${../../dotfiles/darwin-karabiner.json}" "$HOME/.config/karabiner/karabiner.json"
          '';
        };
      homebrew.casks = [ "karabiner-elements" ];
    };
}
