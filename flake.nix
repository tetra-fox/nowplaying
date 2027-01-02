{
  description = "tiny websocket server that broadcasts your currently playing last.fm song";

  inputs.devkit.url = "github:tetra-fox/devkit";

  outputs = {
    self,
    devkit,
  }: let
    eachSystem = devkit.lib.eachSystem devkit.lib.systems;

    cargoToml = builtins.fromTOML (builtins.readFile ./Cargo.toml);
  in {
    packages = eachSystem (pkgs: {
      default = pkgs.rustPlatform.buildRustPackage {
        pname = cargoToml.package.name;
        inherit (cargoToml.package) version;
        src = self;
        cargoLock.lockFile = ./Cargo.lock;
        # buildRustPackage has aws-lc-sys link the system's AWS-LC
        nativeBuildInputs = [pkgs.pkg-config];
        buildInputs = [pkgs.aws-lc];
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
          (devkit.lib.toolchain pkgs ./rust-toolchain.toml)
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

    formatter = devkit.formatter;
  };
}
