{ browserPackages, codex-desktop-linux, config, javascriptPackages, pkgs, ... }:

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
  filesApp = pkgs.writeShellApplication {
    name = "files-app";
    runtimeInputs = [ pkgs.nautilus ];
    text = ''
      exec nautilus --new-window "$@"
    '';
  };
  hyprWindowSwitcher = pkgs.writeShellApplication {
    name = "hypr-window-switcher";
    runtimeInputs = [ pkgs.coreutils pkgs.fuzzel pkgs.gawk pkgs.hyprland pkgs.jq ];
    text = ''
      log="$XDG_RUNTIME_DIR/hypr-window-switcher.log"

      entries="$(
        hyprctl clients -j \
          | jq -r '
              def clean: tostring | gsub("[\t\r\n]+"; " ");

              [.[] | select(.mapped and .address != null)]
              | sort_by(.workspace.id, .class, .title)
              | .[]
              | [
                  .address,
                  (.workspace.id | tostring),
                  "ws \(.workspace.name | clean) | \(.class | clean) | \((.title // "") | clean)"
                ]
              | @tsv
            '
      )"

      selection="$(
        printf '%s\n' "$entries" \
          | cut -f3- \
          | fuzzel --dmenu --only-match --no-sort --prompt "Jump to app: "
      )" || exit 0

      match="$(
        awk -F '\t' -v selection="$selection" '$3 == selection { print; exit }' <<<"$entries"
      )"

      {
        printf 'selection=%q\n' "$selection"
        printf 'match=%q\n' "$match"
      } >"$log"

      if [[ -z "$match" ]]; then
        printf 'match=failed\n' >>"$log"
        exit 0
      fi

      IFS=$'\t' read -r address workspace _ <<<"$match"

      if ! hyprctl dispatch "hl.dsp.focus({ workspace = \"$workspace\" })" >>"$log" 2>&1; then
        printf 'workspace_dispatch=failed workspace=%q\n' "$workspace" >>"$log"
        exit 1
      fi

      sleep 0.05

      if ! hyprctl dispatch "hl.dsp.focus({ window = \"address:$address\" })" >>"$log" 2>&1; then
        printf 'focus_dispatch=failed address=%q\n' "$address" >>"$log"
        exit 1
      fi
    '';
  };
in

{
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking = {
    networkmanager.enable = true;
  };

  time.timeZone = "Europe/London";

  i18n = {
    defaultLocale = "en_GB.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "en_GB.UTF-8";
      LC_IDENTIFICATION = "en_GB.UTF-8";
      LC_MEASUREMENT = "en_GB.UTF-8";
      LC_MONETARY = "en_GB.UTF-8";
      LC_NAME = "en_GB.UTF-8";
      LC_NUMERIC = "en_GB.UTF-8";
      LC_PAPER = "en_GB.UTF-8";
      LC_TELEPHONE = "en_GB.UTF-8";
      LC_TIME = "en_GB.UTF-8";
    };
  };

  console.keyMap = "uk";

  fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];

  services = {
    displayManager.gdm.enable = false;
    desktopManager.gnome.enable = false;

    xserver = {
      enable = true;
      xkb = {
        layout = "gb";
        variant = "";
      };
    };

    printing.enable = true;
    # Nautilus support for trash, removable drives and network locations.
    gvfs.enable = true;
    pulseaudio.enable = false;
    udev.packages = [ pkgs.brightnessctl ];

    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };
  };

  security.rtkit.enable = true;

  users.users.dan = {
    isNormalUser = true;
    description = "dan";
    extraGroups = [ "networkmanager" "video" "wheel" ];
    shell = pkgs.zsh;
  };

  programs = {
    firefox.enable = true;
    git = {
      enable = true;
      config = {
        user = {
          name = "dan";
          email = "danielfisher@outlook.com";
        };
      };
    };
    hyprland.enable = true;
    nano.enable = false;
    zsh = {
      enable = true;
      autosuggestions.enable = true;
      interactiveShellInit = ''
        autoload -Uz history-search-end
        zle -N history-beginning-search-backward-end history-search-end
        zle -N history-beginning-search-forward-end history-search-end

        # Handle both normal and application cursor keys.
        bindkey '^[[A' history-beginning-search-backward-end
        bindkey '^[[B' history-beginning-search-forward-end
        bindkey '^[OA' history-beginning-search-backward-end
        bindkey '^[OB' history-beginning-search-forward-end
      '';
    };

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

  nix = {
    settings.experimental-features = [ "nix-command" "flakes" ];
  };

  nixpkgs.config.allowUnfree = true;

  environment.sessionVariables = {
    EDITOR = "nvim";
    NIXOS_OZONE_WL = "1";
    VISUAL = "nvim";
  };

  environment.etc."hypr/hyprland.lua".text = ''
    ${builtins.readFile ../config/hypr/hyprland.lua}
    ${config.environment.etc."hypr/host.lua".text}
  '';

  systemd.tmpfiles.rules = [
    "d /home/dan/.config 0755 dan users -"
    "d /home/dan/.config/hypr 0755 dan users -"
    "L /home/dan/.config/hypr/hyprland.lua - - - - /etc/hypr/hyprland.lua"
  ];

  environment.etc."xdg/kitty/kitty.conf".text = ''
    font_family JetBrainsMono Nerd Font
    font_size 11.0
  '';

  environment.systemPackages = with pkgs; [
    _1password-cli
    _1password-gui
    bibata-cursors
    btop
    brightnessctl
    javascriptPackages.bun
    codex
    codex-desktop-linux.packages.${pkgs.stdenv.hostPlatform.system}.default
    csharp-ls
    (dotnetCorePackages.combinePackages [
      dotnetCorePackages.sdk_8_0
      dotnetCorePackages.sdk_9_0
      dotnetCorePackages.sdk_10_0
    ])
    fzf
    fuzzel
    git
    grim
    filesApp
    hyprWindowSwitcher
    (pkgs.callPackage ../packages/rider.nix { })
    kdePackages.filelight
    kitty
    libreoffice-qt
    ltex-ls-plus
    lua-language-server
    mpv
    nautilus
    javascriptPackages.nodejs_26
    playerctl
    procps
    pwvucontrol
    pyright
    python3
    ripgrep
    rust-analyzer
    slurp
    tree
    tree-sitter
    typescript-language-server
    typos-lsp
    vscode
    vscode-langservers-extracted
    wdisplays
    wl-clipboard
    yaml-language-server
    yazi
  ] ++ [
    browserPackages.chromium
    browserPackages.librewolf
  ];

  system.stateVersion = "26.05";
}
