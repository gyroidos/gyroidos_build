{
  description = "GyroidOS build tools (cml_tools)";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      inherit (nixpkgs) lib;

      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      forAllSystems = f: lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: {
        cml-tools = pkgs.callPackage ./nix/cml-tools.nix {
          version = self.shortRev or self.dirtyShortRev or "dirty";
        };

        default = self.packages.${pkgs.stdenv.hostPlatform.system}.cml-tools;
      });

      apps = forAllSystems (
        pkgs:
        let
          cml-tools = self.packages.${pkgs.stdenv.hostPlatform.system}.cml-tools;
          mkApp = tool: {
            type = "app";
            program = "${cml-tools}/bin/${tool}";
            meta.description = "Run ${tool} from cml-tools";
          };
        in
        lib.genAttrs cml-tools.tools mkApp // { default = mkApp cml-tools.meta.mainProgram; }
      );

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShellNoCC {
          packages = [ self.packages.${pkgs.stdenv.hostPlatform.system}.cml-tools ];
        };
      });

      formatter = forAllSystems (pkgs: pkgs.nixfmt);
    };
}
