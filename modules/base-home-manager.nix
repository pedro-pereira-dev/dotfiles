{
  flake-parts-lib,
  lib,
  moduleLocation,
  ...
}:
let
  inherit (lib)
    mapAttrs
    mkOption
    types
    ;
  inherit (flake-parts-lib)
    mkSubmoduleOptions
    ;
in
{
  options = {
    flake = mkSubmoduleOptions {
      homeManagerModules = mkOption {
        apply = mapAttrs (
          k: v: {
            _class = "homeManager";
            _file = "${toString moduleLocation}#homeManagerModules.${k}";
            imports = [ v ];
          }
        );
        default = { };
        type = types.lazyAttrsOf types.deferredModule;
      };
    };
  };
}
