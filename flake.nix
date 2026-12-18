{
  description = "mqtt-alive-daemon: reports machine aliveness and checks to Home Assistant via MQTT";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = {
    self,
    nixpkgs,
  }: let
    systems = ["x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin"];
    forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
  in {
    packages = forAll (pkgs: rec {
      mqtt-alive-daemon = pkgs.callPackage ./nix/package.nix {};
      default = mqtt-alive-daemon;
    });
  };
}
