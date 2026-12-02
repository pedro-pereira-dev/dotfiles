# https://nix-darwin.github.io/nix-darwin/manual/
{ inputs, ... }:
let
  hostname = "bra-m0234";
  username = "pereiped";

  filterModules =
    moduleSet: names: builtins.filter (m: m != null) (map (n: moduleSet.${n} or null) names);

  wantedModules = [
    # own configuration
    "bra-m0234-config"

    # system configuration
    "base"
    "darwin-homebrew"
    "darwin-settings"

    # system utils
    "darwin-mbio-sudo"

    # apps
    "darwin-alt-tab"
    "darwin-karabiner"
    "darwin-rectangle"
    "neovim"
  ];

  darwinModules = filterModules (inputs.self.darwinModules or { }) wantedModules;
  homeManagerModules = filterModules (inputs.self.modules.home-manager or { }) wantedModules;
in
{
  # adds home manager
  flake-file.inputs.home-manager.inputs.nixpkgs.follows = "nixpkgs";
  flake-file.inputs.home-manager.url = "github:nix-community/home-manager";

  # imports home manager
  flake.darwinConfigurations.${hostname} = inputs.darwin.lib.darwinSystem {
    modules = [ inputs.home-manager.darwinModules.home-manager ] ++ darwinModules;
  };

  # configures system
  flake.darwinModules.bra-m0234-config =
    {
      config,
      pkgs,
      ...
    }:
    {
      networking.hostName = hostname;
      nixpkgs.hostPlatform = "aarch64-darwin";

      system.primaryUser = username;
      system.stateVersion = 7;

      # adds bash
      environment.shells = [ pkgs.bashInteractive ];
      programs.bash.completion.enable = true;
      programs.bash.enable = true;
      # sets up user default shell
      users.users.${config.system.primaryUser} = {
        home = "/Users/${config.system.primaryUser}";
        shell = pkgs.bashInteractive;
      };
      # sets up shell variables
      environment.variables.LANG = "en_US.UTF-8";
      environment.variables.LC_ALL = "en_US.UTF-8";
      # changes user system shell
      system.activationScripts.postActivation.text = ''
        dscl . -create /Users/${config.system.primaryUser} UserShell ${pkgs.bashInteractive}/bin/bash
      '';

      fonts.packages = with pkgs; [
        maple-mono.NF
        nerd-fonts.code-new-roman
      ];

      homebrew.casks = [
        "firefox"
        "google-chrome"
        "handy"
        "microsoft-outlook"
        "microsoft-teams"
        "tunnelblick"
      ];

      home-manager.useGlobalPkgs = true;
      home-manager.useUserPackages = true;

      home-manager.users.${config.system.primaryUser} = {
        imports = homeManagerModules;
        home.stateVersion = "25.11";
        home.packages = with pkgs; [
          alacritty
          fzf
          git
          gnupg
          lazygit
          lima
          qemu
          tmux
        ];
        home.sessionPath = [ "$HOME/.local/bin" ];
        home.file.".local/bin/code" = {
          executable = true;
          source = ../../dotfiles/code;
        };
        home.file.".gitconfig".source = ../../dotfiles/gitconfig;
        home.file.".gitconfig.mercedes".source = ../../dotfiles/gitconfig.mercedes;
        home.file.".ssh/config" = {
          force = true;
          source = ../../dotfiles/ssh.conf;
        };
        home.file.".config/tmux/tmux.conf".source = ../../dotfiles/tmux.conf;
        targets.darwin.copyApps.enable = true;
        targets.darwin.linkApps.enable = false;
      };

      # wip
      # environment.systemPath = [
      #   "/run/current-system/sw/bin"
      #   "/opt/homebrew/bin"
      #   "/opt/homebrew/sbin"
      # ];
      # home-manager.useGlobalPkgs = true;
      # home-manager.useUserPackages = true;

      # home-manager.users.${username} = {
      #   imports = homeMods;
      #   home.username = username;
      #   home.homeDirectory = "/Users/${username}";
      #   home.stateVersion = "20.09";
      #   targets.darwin.copyApps.enable = true;
      #   targets.darwin.linkApps.enable = false;
      # };

      # wip

    };
}
