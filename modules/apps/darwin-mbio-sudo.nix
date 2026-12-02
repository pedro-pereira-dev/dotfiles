{
  flake.darwinModules.darwin-mbio-sudo =
    { pkgs, ... }:
    {
      environment.interactiveShellInit = ''
        export PATH="/run/current-system/sw/bin:$PATH"
      '';

      environment.systemPackages = [
        (pkgs.writeScriptBin "sudo" (builtins.readFile ../../dotfiles/script_mbio_sudo_wrapper.sh))
      ];
    };
}
