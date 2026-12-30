{
  description = "Cropple FREE, an Android game, on a PC with keyboard, mouse or gamepad";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      packages.${system} = rec {
        cropple-free = pkgs.callPackage ./package.nix { };
        default = cropple-free;
      };

      overlays.default = final: _prev: {
        cropple-free = final.callPackage ./package.nix { };
      };

      # programs.cropple-free.enable = true;
      nixosModules.default = import ./nix/module.nix [ "environment" "systemPackages" ];
      homeManagerModules.default = import ./nix/module.nix [ "home" "packages" ];

      checks.${system} = {
        build = self.packages.${system}.default;
        shellcheck = pkgs.runCommand "shellcheck" { } ''
          ${pkgs.shellcheck}/bin/shellcheck ${./cropple-free} ${./make-zip} ${./android/build.sh}
          touch $out
        '';
      };
    };
}
