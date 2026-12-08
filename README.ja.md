# ch32fun Nix Flake テンプレート

[ch32fun](https://github.com/cnlohr/ch32fun) を使用してファームウェアをビルド・書き込みするための Nix Flake テンプレートです。

## 初期化

空のディレクトリでテンプレートを初期化します：

```bash
nix flake init -t github:t3u-tsu/ch32fun-flake
```

以下のファイルが生成されます：
- `flake.nix` （Nix 開発シェル環境）
- `Makefile` （ch32fun ビルド設定インクルード）
- `main.c` （LED点滅コードサンプル）
- `funconfig.h` （マイコン設定用ヘッダー）
- `.gitignore`

## 使用方法

開発環境シェルに入ります：

```bash
nix develop
```
*（※ 初回起動時に、LSPのインクルード解決用に SDK が `./ch32fun` および `./misc` へ自動抽出されます。）*

ファームウェアのビルド：

```bash
make build
```

WCH-LinkE を使用した書き込み：

```bash
make flash
```

ビルド成果物のクリーン：

```bash
make clean
```

## Linux USB 書き込み権限設定 (udev ルール)

### 一般的な Linux
```bash
# `nix develop` 内から実行
sudo cp "$MINICHLINK/../lib/udev/rules.d/99-minichlink.rules" /etc/udev/rules.d/
sudo udevadm control --reload-rules && sudo udevadm trigger
```

### NixOS
`/etc/nixos/configuration.nix` に以下を追記します：
```nix
services.udev.extraRules = ''
  SUBSYSTEM=="usb", ATTRS{idVendor}=="1a86", ATTRS{idProduct}=="8010", GROUP="dialout", MODE="0660"
  SUBSYSTEM=="usb", ATTRS{idVendor}=="1a86", ATTRS{idProduct}=="8012", GROUP="dialout", MODE="0660"
'';
```
