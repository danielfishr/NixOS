{ pkgs, ... }:

let
  napNvim = pkgs.vimUtils.buildVimPlugin {
    pname = "nap.nvim";
    version = "31cad2b5";
    src = pkgs.fetchFromGitHub {
      owner = "liangxianzhe";
      repo = "nap.nvim";
      rev = "31cad2b5d2ff4ee3fbeb855b9edb5921fa54be2a";
      hash = "sha256-k+iaj7LgQzO/H0u+p9djKdH8dkFgZ5ZckhDuOMjcmvY=";
    };
  };
  # Pin the release commit independently of the Nixpkgs plugin version.
  copilotLua = pkgs.vimPlugins.copilot-lua.overrideAttrs (final: _: {
    version = "3.2.12";
    name = "vimplugin-copilot.lua-${final.version}";
    src = pkgs.fetchFromGitHub {
      owner = "zbirenbaum";
      repo = "copilot.lua";
      rev = "7eb62241188f9145a7e39fe8d1624c8c68c5bcda";
      hash = "sha256-k/DPT9V5UWJRMfJEHBeuv9+LqJoNHFEUVNiAfXnZzZE=";
    };
  });
in
{
  programs = {
    nano.enable = false;

    neovim = {
      enable = true;
      package = pkgs.neovim-unwrapped;
      configure = {
        customLuaRC = ''
          ${builtins.readFile ../config/nvim/init.lua}

          local config_dir = vim.fn.stdpath("config")
          local init_lua = config_dir .. "/init.lua"
          local init_vim = config_dir .. "/init.vim"

          if vim.fn.filereadable(init_lua) == 1 then
            dofile(init_lua)
          elseif vim.fn.filereadable(init_vim) == 1 then
            vim.cmd.source(vim.fn.fnameescape(init_vim))
          end
        '';
        packages.default.start =
          (with pkgs.vimPlugins; [
            blink-cmp
            codecompanion-nvim
            conform-nvim
            dracula-nvim
            fzf-lua
            gitsigns-nvim
            lualine-nvim
            marks-nvim
            mason-lspconfig-nvim
            mason-nvim
            mini-align
            mini-indentscope
            mini-move
            mini-splitjoin
            noice-nvim
            nui-nvim
            nvim-lspconfig
            nvim-notify
            nvim-surround
            nvim-tree-lua
            nvim-treesitter
            nvim-treesitter-context
            nvim-treesitter-textobjects
            nvim-web-devicons
            plenary-nvim
            render-markdown-nvim
            rose-pine
            vim-floaterm
            which-key-nvim
            yanky-nvim
          ])
          ++ [ napNvim copilotLua ];
      };
    };
  };

  environment.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
  };
}
