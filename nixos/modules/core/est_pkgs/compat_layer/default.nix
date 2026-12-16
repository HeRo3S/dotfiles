{ inputs, pkgs, pkgs2505, ... }:

let
  bleedingEdge = import inputs.nixpkgs-bleeding-edge {
    inherit (pkgs.stdenv.hostPlatform) system;
    config.allowUnfree = true;
  };
in {
  environment.systemPackages = with pkgs; [
    wineWow64Packages.staging
    winetricks
    pkgs2505.bottles
    lutris
    dxvk
    bleedingEdge.protonup-qt
  ];
  services.flatpak.enable = true;
}
