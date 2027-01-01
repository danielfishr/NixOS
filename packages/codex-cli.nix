{ fetchurl, stdenvNoCC }:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "codex";
  version = "0.180.0";

  src = fetchurl {
    url = "https://registry.npmjs.org/@openai/codex/-/codex-${finalAttrs.version}-linux-x64.tgz";
    hash = "sha512-J4NDVus5omTCK+onN+a8KFUcXmP2ddc3FB/FPikrGQfIU5eJyMZ/5gu5bvp49+9pbbvx2YwO6VDMqmT+arcyQg==";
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
