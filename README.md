# ch32fun Nix Flake Template

A Nix Flake template for building and flashing firmware using [ch32fun](https://github.com/cnlohr/ch32fun).

## Initialization

Initialize the template in an empty directory:

```bash
nix flake init -t github:t3u-tsu/ch32fun-flake
```

This generates:
- `flake.nix` (Nix development shell environment)
- `Makefile` (includes the ch32fun build configuration)
- `main.c` (simple LED blink code)
- `funconfig.h` (configuration header)
- `.gitignore`

## Usage

Enter the development environment:

```bash
nix develop
```
*(Note: On the first run, the ch32fun SDK is automatically extracted to `./ch32fun` and `./misc` for LSP include resolution.)*

Build the firmware:

```bash
make build
```

Flash the firmware using WCH-LinkE:

```bash
make flash
```

Clean build outputs:

```bash
make clean
```

## Linux USB Permissions (Udev Rules)

### Standard Linux
```bash
# Run inside `nix develop`
sudo cp "$MINICHLINK/../lib/udev/rules.d/99-minichlink.rules" /etc/udev/rules.d/
sudo udevadm control --reload-rules && sudo udevadm trigger
```

### NixOS
Add this to `/etc/nixos/configuration.nix`:
```nix
services.udev.extraRules = ''
  SUBSYSTEM=="usb", ATTRS{idVendor}=="1a86", ATTRS{idProduct}=="8010", GROUP="dialout", MODE="0660"
  SUBSYSTEM=="usb", ATTRS{idVendor}=="1a86", ATTRS{idProduct}=="8012", GROUP="dialout", MODE="0660"
'';
```
