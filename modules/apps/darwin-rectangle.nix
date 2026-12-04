{
  flake.darwinModules.darwin-rectangle =
    { config, pkgs, ... }:
    let
      config-file = ../../dotfiles/darwin-rectangle.json;
      config-hash = builtins.hashFile "sha256" config-file;
    in
    {
      home-manager.users.${config.system.primaryUser} =
        { lib, ... }:
        {
          home.activation.rectangle-config = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
            run mkdir -p "$HOME/Library/Application Support/Rectangle" "$HOME/.local/state/rectangle"
            if [ "$(cat "$HOME/.local/state/rectangle/seeded.sha256" 2>/dev/null)" != "${config-hash}" ]; then
              run install -m 644 "${config-file}" "$HOME/Library/Application Support/Rectangle/RectangleConfig.json"
              run sh -c 'echo "${config-hash}" > "$HOME/.local/state/rectangle/seeded.sha256"'
            fi
          '';
          home.packages = [ pkgs.rectangle ];
        };
    };
}
