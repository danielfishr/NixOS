{
  description = "Dan's NixOS configurations";

  inputs = {
    dms = {
      url = "github:duxlabs-dev/dux-shell/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dms-greeter = {
      url = "github:duxlabs-dev/dux-greeter/v2.2.2";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.dank-qml-common.follows = "dms/dank-qml-common";
      inputs.dux-qt-runtime.follows = "dms/dux-qt-runtime";
    };
    codex-desktop-linux = {
      url = "github:ilysenko/codex-desktop-linux";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    javascript-nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable-small";
    # Supported Immich without upgrading the working desktop/graphics stack.
    immich-nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    # Independent pins: updating one browser does not update the system or the other.
    chromium-nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    librewolf-nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
  };

  outputs = { dms, dms-greeter, codex-desktop-linux, nixpkgs, javascript-nixpkgs, immich-nixpkgs, chromium-nixpkgs, librewolf-nixpkgs, ... }:
    let
      mkHost = nixpkgsInput: system: configuration: nixpkgsInput.lib.nixosSystem {
        inherit system;
        modules = [ configuration ];
        specialArgs = {
          inherit dms dms-greeter codex-desktop-linux;
          primaryUser = {
            name = "dan";
            email = "danielfisher@outlook.com";
          };
          javascriptPackages = javascript-nixpkgs.legacyPackages.${system};
          immichPackage = immich-nixpkgs.legacyPackages.${system}.immich;
          immichRedisPackage = immich-nixpkgs.legacyPackages.${system}.redis;
          browserPackages = {
            chromium = chromium-nixpkgs.legacyPackages.${system}.chromium;
            librewolf = librewolf-nixpkgs.legacyPackages.${system}.librewolf;
          };
        };
      };
    in {
      devShells = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ] (system:
        let pkgs = nixpkgs.legacyPackages.${system};
        in {
          default = pkgs.mkShell {
            packages = with pkgs; [
              nixfmt
              statix
              deadnix
              shellcheck
              shfmt
              stylua
              ruff
              nvd
            ];
          };
        });

      nixosConfigurations = {
        utm-on-mac14 = mkHost nixpkgs "aarch64-linux" ./hosts/utm-on-mac14/configuration.nix;
        g14 = mkHost nixpkgs "x86_64-linux" ./hosts/g14/configuration.nix;
      };
    };
}
