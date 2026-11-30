{
  flake.darwinModules.neovim =
    { config, pkgs, ... }:
    let
      user = config.system.primaryUser;
      github-monochrome-nvim = pkgs.vimUtils.buildVimPlugin {
        pname = "github-monochrome.nvim";
        version = "unstable-2026-11-30";
        src = pkgs.fetchFromGitHub {
          owner = "idr4n";
          repo = "github-monochrome.nvim";
          rev = "e77321ecd5a68f020d9c543592e222d7786169bf";
          hash = "sha256-2+ie8X+ssWuDzkW4QztsROA5eDiCIkQIGvTxUsibEK4=";
        };
      };
    in
    {
      home-manager.users.${user} = {
        home.packages = with pkgs; [
          ansible-language-server
          bash-language-server
          lua-language-server
          luaPackages.luacheck
          oxlint
          prettier
          shellcheck
          shfmt
          stylelint
          stylua
          vscode-langservers-extracted
          vue-language-server
          vtsls
          yaml-language-server
        ];
        home.sessionVariables.VUE_TS_PLUGIN = "${pkgs.vue-language-server}/lib/language-tools/packages/typescript-plugin";
        home.file.".local/bin/nvim-reloadable" = {
          executable = true;
          source = ../../dotfiles/nvim-reloadable;
        };
        programs.neovim = {
          enable = true;
          withPython3 = false;
          withRuby = false;
          extraLuaConfig = builtins.readFile ../../dotfiles/nvim/init.lua;
          plugins = with pkgs.vimPlugins; [
            blink-cmp
            conform-nvim
            dashboard-nvim
            fzf-lua
            github-monochrome-nvim
            lualine-nvim
            mini-nvim
            nvim-lint
            nvim-lspconfig
            (nvim-treesitter.withAllGrammars)
            nvim-web-devicons
            oil-nvim
            quicker-nvim
            vim-tmux-navigator
          ];
        };
      };
    };
}
