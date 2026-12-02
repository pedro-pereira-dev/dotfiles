{
  flake.darwinModules.darwin-rectangle =
    { config, pkgs, ... }:
    {
      home-manager.users.${config.system.primaryUser} =
        { lib, ... }:
        {
          home.activation.rectangle-config = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
            run mkdir -p "$HOME/Library/Application Support/Rectangle"
            run install -m 644 "${../../dotfiles/darwin-rectangle.json}" "$HOME/Library/Application Support/Rectangle/RectangleConfig.json"
          '';
          home.packages = [ pkgs.rectangle ];
        };
    };
}
