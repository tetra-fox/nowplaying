{
  description = "tiny websocket server that broadcasts your currently playing last.fm song";

  inputs.ci.url = "github:tetra-fox/ci";

  outputs = {
    self,
    ci,
  }: let
    eachSystem = ci.lib.eachSystem ci.lib.systems;

    cargoToml = builtins.fromTOML (builtins.readFile ./Cargo.toml);
  in {
    packages = eachSystem (pkgs: {
      default = pkgs.rustPlatform.buildRustPackage {
        pname = cargoToml.package.name;
        inherit (cargoToml.package) version;
        src = self;
        cargoLock.lockFile = ./Cargo.lock;
        meta = {
          inherit (cargoToml.package) description;
          homepage = "https://github.com/tetra-fox/nowplaying";
          license = pkgs.lib.licenses.agpl3Plus;
          mainProgram = "nowplaying";
          platforms = pkgs.lib.platforms.unix;
        };
      };
    });

    apps = eachSystem (pkgs: {
      default = {
        type = "app";
        program = "${self.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/nowplaying";
      };
    });

    devShells = eachSystem (pkgs: {
      default = pkgs.mkShell {
        packages = [
          (ci.lib.toolchain pkgs ./rust-toolchain.toml)
          pkgs.just
        ];
      };
    });

    nixosModules.default = {
      lib,
      pkgs,
      ...
    }: {
      imports = [./module.nix];
      services.nowplaying.package = lib.mkDefault self.packages.${pkgs.stdenv.hostPlatform.system}.default;
    };
    nixosModules.nowplaying = self.nixosModules.default;

    formatter = ci.formatter;
  };
}
