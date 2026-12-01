{ curl, fetchurl, jetbrains, libsecret, stdenv }:

let
  version = "2026.3.0.2";
  sources = {
    x86_64-linux = {
      url = "https://download.jetbrains.com/rider/JetBrains.Rider-${version}.tar.gz";
      hash = "sha256-0+hDE1lw1IxYAzaQIpv1llSXq1seEbrBuecHQyMiA7c=";
    };
    aarch64-linux = {
      url = "https://download.jetbrains.com/rider/JetBrains.Rider-${version}-aarch64.tar.gz";
      hash = "sha256-tqIpzdrqKS6CFNv66aZw3Qp6FpPD6vpswF+dvUjHZoU=";
    };
  };
in
# Keep Nixpkgs' launchers, native-library patches and .NET runtime integration.
jetbrains.rider.overrideAttrs (previous: {
  inherit version;
  src = fetchurl sources.${stdenv.hostPlatform.system};
  buildInputs = previous.buildInputs ++ [ curl libsecret ];
  autoPatchelfIgnoreMissingDeps = (previous.autoPatchelfIgnoreMissingDeps or []) ++ [
    # Optional MSAL broker: WebKitGTK 4.0 was removed from this Nixpkgs pin.
    "libwebkit2gtk-4.0.so.37"
    "libjavascriptcoregtk-4.0.so.18"
    "libsoup-2.4.so.1"
    # The bundled Android debugger agent runs on the device, not the host.
    "liblog.so"
  ];
  meta = previous.meta // {
    # Nixpkgs marks its older Rider source insecure for CVE-2026-111497.
    # JetBrains fixed it in 2026.3.0.1; this override packages 2026.3.0.2.
    knownVulnerabilities = [ ];
  };
  passthru = previous.passthru // {
    buildNumber = "263.7307.355";
  };
})
