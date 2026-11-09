{ inputs, ... }:
{
  imports = [
    ./home.nix
  ];

  nix.registry.nixpkgs.flake = inputs.nixpkgs;

  nix.gc = {
    automatic = true;
    dates = "Sun 10:00";
    persistent = true;
    options = "--delete-older-than 30d";
  };
}
