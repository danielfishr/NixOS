{ codex-desktop-linux, javascriptPackages, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    javascriptPackages.bun
    codex
    codex-desktop-linux.packages.${pkgs.stdenv.hostPlatform.system}.default
    csharp-ls
    (dotnetCorePackages.combinePackages [
      dotnetCorePackages.sdk_8_0
      dotnetCorePackages.sdk_9_0
      dotnetCorePackages.sdk_10_0
    ])
    git
    (pkgs.callPackage ../packages/rider.nix { })
    ltex-ls-plus
    lua-language-server
    javascriptPackages.nodejs_26
    pyright
    python3
    rust-analyzer
    tree-sitter
    typescript-language-server
    typos-lsp
    vscode
    vscode-langservers-extracted
    yaml-language-server
  ];
}
