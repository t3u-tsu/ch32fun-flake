{
  description = "A clean standalone Nix Flake template for ch32fun projects";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    ch32fun-src = {
      url = "github:cnlohr/ch32fun";
      flake = false;
    };
  };

  outputs = { self, nixpkgs, flake-utils, ch32fun-src }:
    let
      # Define templates exported by this flake (points to itself)
      templates.default = {
        path = ./.;
        description = "A minimal ch32fun project template";
      };

      systemOutputs = flake-utils.lib.eachDefaultSystem (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};

          # Host tool minichlink for flashing/debugging
          minichlink = pkgs.stdenv.mkDerivation {
            pname = "minichlink";
            version = "unstable";
            src = ch32fun-src;
            sourceRoot = "source/minichlink";

            nativeBuildInputs = [ pkgs.pkg-config ];
            buildInputs = [ pkgs.libusb1 ]
              ++ pkgs.lib.optionals pkgs.stdenv.isLinux [ pkgs.udev ];

            buildPhase = ''
              runHook preBuild
              ${if pkgs.stdenv.isDarwin then "make minichlink" else "make"}
              runHook postBuild
            '';

            installPhase = ''
              runHook preInstall
              mkdir -p $out/bin
              cp minichlink $out/bin/

              if [ -f 99-minichlink.rules ]; then
                mkdir -p $out/lib/udev/rules.d
                cp 99-minichlink.rules $out/lib/udev/rules.d/
              fi
              runHook postInstall
            '';
          };

          riscv-toolchain = pkgs.pkgsCross.riscv32-embedded.buildPackages.gcc;
        in
        {
          packages = {
            inherit minichlink;
            default = minichlink;
          };

          devShells.default = pkgs.mkShell {
            name = "ch32fun-devshell";

            nativeBuildInputs = [
              pkgs.gnumake
              riscv-toolchain
              minichlink
              pkgs.pkg-config
            ];

            buildInputs = [
              pkgs.libusb1
            ] ++ pkgs.lib.optionals pkgs.stdenv.isLinux [ pkgs.udev ];

            shellHook = ''
              export PREFIX="riscv32-none-elf"
              export MINICHLINK="${minichlink}/bin"

              # Copy ch32fun SDK and support files locally for writable access and LSP support
              if [ ! -d ch32fun ]; then
                mkdir -p ch32fun
                cp -r "${ch32fun-src}/ch32fun/"* ch32fun/
                chmod -R +w ch32fun
                echo "Copied ch32fun SDK to ./ch32fun for local compilation and LSP support."
              fi
              if [ ! -d misc ]; then
                mkdir -p misc
                cp -r "${ch32fun-src}/misc/"* misc/
                chmod -R +w misc
                echo "Copied support libraries to ./misc for rv32ec linking."
              fi
              export CH32FUN=$(pwd)/ch32fun

              echo "=========================================================="
              echo "  ch32fun development environment loaded!"
              echo "  Tools available: riscv32-none-elf-gcc, minichlink"
              echo "  SDK path: $CH32FUN"
              echo "=========================================================="
            '';
          };
        }
      );
    in
      systemOutputs // { inherit templates; };
}
