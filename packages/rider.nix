{ curl, fetchurl, jetbrains, libsecret, libsoup_3, stdenv, webkitgtk_4_1 }:

let
  version = "2026.3.2.1";
  sources = {
    x86_64-linux = {
      url = "https://download.jetbrains.com/rider/JetBrains.Rider-${version}.tar.gz";
      hash = "sha256-QNpj2YIcz45O/MEpkoxxvEc7jm+Om+nb7fjttdi6DzE=";
    };
    aarch64-linux = {
      url = "https://download.jetbrains.com/rider/JetBrains.Rider-${version}-aarch64.tar.gz";
      hash = "sha256-QN7WIxXHHJjf4+Ir1ue/uAOJK8Md08lPQ8YnoELKrcE=";
    };
  };
in
# Keep Nixpkgs' launchers, native-library patches and .NET runtime integration.
jetbrains.rider.overrideAttrs (previous: {
  inherit version;
  src = fetchurl sources.${stdenv.hostPlatform.system};
  # Native Microsoft authentication uses WebKitGTK 4.1 and libsoup 3.
  buildInputs = previous.buildInputs ++ [ curl libsecret libsoup_3 webkitgtk_4_1 ];
  autoPatchelfIgnoreMissingDeps = (previous.autoPatchelfIgnoreMissingDeps or []) ++ [
    # The bundled Android debugger agent runs on the device, not the host.
    "liblog.so"
  ];
  meta = previous.meta // {
    # Nixpkgs marks its older Rider source insecure for CVE-2026-111497.
    # JetBrains fixed it in 2026.3.0.1; this override packages 2026.3.2.1.
    knownVulnerabilities = [ ];
  };
  passthru = previous.passthru // {
    buildNumber = "263.9005.134";
  };
})
