# The release's own build: the archive from the GitHub release, checked against the checksum in
# release.json. native-packages writes that file from packaging/nix/release.json.in when a release
# is published (native-packages.yaml), so nothing here changes by hand between releases.
{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
}: let
  release = lib.importJSON ./release.json;
  inherit (stdenv.hostPlatform) system;
  asset = release.${system} or (throw "mqtt-alive-daemon has no release build for ${system}");
in
  stdenv.mkDerivation {
    pname = "mqtt-alive-daemon";
    inherit (release) version;
    src = fetchurl {inherit (asset) url sha256;};
    # The archive holds its files at its root.
    sourceRoot = ".";
    # The Linux build links glibc, which NixOS keeps in the store.
    nativeBuildInputs = lib.optional stdenv.hostPlatform.isLinux autoPatchelfHook;
    dontConfigure = true;
    dontBuild = true;
    # The macOS build is signed and notarized: stripping it would break that.
    dontStrip = true;
    installPhase = ''
      runHook preInstall
      install -Dm755 mqtt-alive-daemon $out/bin/mqtt-alive-daemon
      install -Dm644 LICENSE $out/share/licenses/mqtt-alive-daemon/LICENSE
      install -Dm644 config.yaml.example $out/share/doc/mqtt-alive-daemon/config.yaml.example
      runHook postInstall
    '';
    meta = {
      description = "Reports machine aliveness and checks to Home Assistant via MQTT";
      homepage = "https://github.com/crmne/mqtt-alive-daemon";
      changelog = "https://github.com/crmne/mqtt-alive-daemon/releases/tag/v${release.version}";
      license = lib.licenses.mit;
      sourceProvenance = [lib.sourceTypes.binaryNativeCode];
      platforms = ["x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin"];
      mainProgram = "mqtt-alive-daemon";
    };
  }
