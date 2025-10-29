{
  description = "Modified KernelShark";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs";
  };

  outputs = {
    self,
    nixpkgs,
  }: let
    pkgs = nixpkgs.legacyPackages.x86_64-linux;
    inherit (pkgs.kdePackages) qtbase qtwayland qtscxml wrapQtAppsHook;
    inherit (pkgs.xorg) libXi libXmu xhost;
  in {
    packages.x86_64-linux.default = pkgs.callPackage ./build.nix {
      inherit
        qtbase
        qtwayland
        qtscxml
        wrapQtAppsHook
        libXi
        libXmu
        xhost
        ;
    };

    devShells.x86_64-linux.default = pkgs.mkShell {
      inputsFrom = [self.packages.x86_64-linux.default];
      buildInputs = with pkgs; [
        gdb

        # shelhook portion
        kdePackages.wrapQtAppsHook
        makeWrapper
        bashInteractive
      ];

      # env vars that qtapps might expect
      shellHook = ''
        bashdir=$(mktemp -d)
        makeWrapper "$(type -p bash)" "$bashdir/bash" "''${qtWrapperArgs[@]}"
        exec "$bashdir/bash"
      '';
    };
  };
}
