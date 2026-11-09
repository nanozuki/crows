{ inputs, ... }:
{
  imports = [
    ./home.nix
    ./vimr.nix
  ];

  nix.registry.nixpkgs.flake = inputs.nixpkgs;

  nix.gc = {
    automatic = true;
    interval = {
      Weekday = 0;
      Hour = 10;
      Minute = 0;
    };
    options = "--delete-older-than 30d";
  };
}
