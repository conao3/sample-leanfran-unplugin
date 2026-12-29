{
  description = "Bundle and test .lean files directly in Vite and Vitest";

  inputs = {
    lean-leanfran.url = "github:conao3/lean-leanfran/v0.33.0";
    nixpkgs.follows = "lean-leanfran/nixpkgs";
    flake-parts.follows = "lean-leanfran/flake-parts";
    treefmt-nix.follows = "lean-leanfran/treefmt-nix";
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ inputs.treefmt-nix.flakeModule ];
      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];
      perSystem =
        { pkgs, system, ... }:
        let
          nodejs = pkgs.nodejs_26;
          pnpm = pkgs.pnpm.override { nodejs-slim = pkgs.nodejs-slim_26; };
          lean4 = pkgs.lean4;
          leanfran = inputs.lean-leanfran.packages.${system}.leanfran;
          src = pkgs.lib.fileset.toSource {
            root = ./.;
            fileset = pkgs.lib.fileset.unions [
              ./examples
              ./lean-toolchain
              ./package.json
              ./pnpm-lock.yaml
              ./pnpm-workspace.yaml
              ./scripts
              ./src
              ./test
              ./tsconfig.json
              ./vite.config.ts
            ];
          };
        in
        {
          packages.default = pkgs.stdenv.mkDerivation (finalAttrs: {
            pname = "sample-leanfran-unplugin";
            version = "0.0.0";
            inherit src;
            pnpmDeps = pkgs.fetchPnpmDeps {
              inherit (finalAttrs) pname version src;
              inherit pnpm;
              fetcherVersion = 5;
              hash = "sha256-RGBkUNYZE1cgZ+axlp5HnlauA1kPStMjPHG2JqD1rWw=";
            };
            nativeBuildInputs = [
              nodejs
              pnpm
              pkgs.pnpmConfigHook
              lean4
              leanfran
              pkgs.makeWrapper
            ];
            buildPhase = ''
              runHook preBuild
              export HOME="$TMPDIR"
              pnpm exec vite build
              runHook postBuild
            '';
            installPhase = ''
              runHook preInstall
              install -Dm644 dist/main.mjs "$out/lib/sample-leanfran-unplugin/dist/main.mjs"
              install -Dm644 package.json "$out/lib/sample-leanfran-unplugin/package.json"
              makeWrapper ${nodejs}/bin/node "$out/bin/sample-leanfran-unplugin" \
                --add-flags "$out/lib/sample-leanfran-unplugin/dist/main.mjs"
              runHook postInstall
            '';
            meta.mainProgram = "sample-leanfran-unplugin";
          });
          devShells.default = pkgs.mkShell {
            packages = [
              (leanfran.overrideAttrs { doCheck = false; })
              lean4
              nodejs
              pnpm
              pkgs.gnumake
            ];
          };
          treefmt.programs.nixfmt.enable = true;
        };
    };
}
