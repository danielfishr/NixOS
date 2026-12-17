{ fetchurl, stdenvNoCC }:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "codex";
  version = "0.178.0";

  src = fetchurl {
    url = "https://registry.npmjs.org/@openai/codex/-/codex-${finalAttrs.version}-linux-x64.tgz";
    hash = "sha512-B/+rnXGqC65TJO29PE38R2W/q+fdUe3l/+EMtStML5l2+0RHWO++8U2nOYMz26CYIeXO4b/m6eQluGbi9Upb+g==";
  };

  # Keep the upstream executable and its bundled helpers together.
  dontFixup = true;
  installPhase = ''
    mkdir -p "$out"
    cp -r vendor/x86_64-unknown-linux-musl/. "$out/"
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    "$out/bin/codex" --version | grep -Fx "codex-cli $version"
  '';

  meta.platforms = [ "x86_64-linux" ];
})
