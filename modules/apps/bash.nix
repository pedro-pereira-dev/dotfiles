{
  flake.homeManagerModules.bash = {
    programs.bash.enable = true;
    programs.bash.enableCompletion = true;
    programs.bash.initExtra = builtins.readFile ../../dotfiles/bashrc;
  };
}
