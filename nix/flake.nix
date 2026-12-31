{
  description = "Melocoton desktop database client";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs =
    { nixpkgs, ... }:
    let
      release = builtins.fromJSON (builtins.readFile ./release.json);
      melocoton = nixpkgs.legacyPackages.x86_64-linux.callPackage ./package.nix {
        inherit (release) version source;
      };
    in
    {
      packages.x86_64-linux = {
        inherit melocoton;
        default = melocoton;
      };
    };
}
