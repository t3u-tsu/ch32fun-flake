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

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
      ch32fun-src,
    }:
    let
      templates.default = {
        path = ./.;
        description = "A minimal ch32fun project template";
      };

      systemOutputs = flake-utils.lib.eachDefaultSystem (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          isLinux = pkgs.stdenv.hostPlatform.isLinux;

          minichlink = pkgs.stdenv.mkDerivation {
            pname = "minichlink";
            version = "unstable";
            src = ch32fun-src;
            sourceRoot = "source/minichlink";

            nativeBuildInputs = [ pkgs.pkg-config ];
            buildInputs = [ pkgs.libusb1 ] ++ pkgs.lib.optionals isLinux [ pkgs.udev ];

            makeFlags = [ "VERSION=${ch32fun-src.shortRev or "unknown"}" ];
            buildFlags = [ "minichlink" ];

            installPhase = ''
              runHook preInstall
              install -Dm755 minichlink "$out/bin/minichlink"

              if [ -f 99-minichlink.rules ]; then
                install -Dm644 99-minichlink.rules "$out/lib/udev/rules.d/99-minichlink.rules"
              fi
              runHook postInstall
            '';

            doInstallCheck = true;
            nativeInstallCheckInputs = pkgs.lib.optionals isLinux [ pkgs.udevCheckHook ];

            meta = {
              description = "Programmer and debugger for WCH CH32V/CH5xx microcontrollers";
              homepage = "https://github.com/cnlohr/ch32fun";
              mainProgram = "minichlink";
            };
          };

          riscv-toolchain = pkgs.pkgsCross.riscv32-embedded.buildPackages.gcc;
        in
        {
          formatter = pkgs.nixfmt-tree;

          packages = {
            inherit minichlink;
            default = minichlink;
          };

          checks = {
            inherit minichlink;
          };

          devShells.default = pkgs.mkShell {
            name = "ch32fun-devshell";

            packages = [
              pkgs.gnumake
              riscv-toolchain
              minichlink
            ];

            shellHook = ''
              export PREFIX="riscv32-none-elf"
              export MINICHLINK="${minichlink}/bin"

              # Copy SDK and support files locally for writable build artifacts and LSP include resolution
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
              export CH32FUN="$PWD/ch32fun"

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
