{
  flake.darwinModules.darwin-alt-tab =
    { config, pkgs, ... }:
    {
      home-manager.users.${config.system.primaryUser} =
        { lib, ... }:
        {
          home.activation.alt-tab-config = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
            run /usr/bin/defaults import com.lwouis.alt-tab-macos "${../../dotfiles/darwin-alt-tab.plist}"
          '';
          home.packages = [ pkgs.alt-tab-macos ];
        };
    };
}
