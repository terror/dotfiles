{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nix-darwin, ... }:
    let
      host =
        name:
        nix-darwin.lib.darwinSystem {
          modules = [
            ./configuration.nix
            ./homebrew.nix
            {
              networking.computerName = name;
              networking.hostName = name;
            }
          ];
        };
    in
    {
      darwinConfigurations."Liams-MacBook-Pro" = host "Liams-MacBook-Pro";
    };
}
