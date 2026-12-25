# build-essential

C / C++ のコンパイラとリンカ (build-essential) を入れる

## sandbox への変更

- `build-essential` (`gcc` / `g++` / `make` / libc の開発用ファイルなど) が apt で入る
- install hook の実行中だけ、apt のミラーへの接続が許可される

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/common/build-essential"
```

## 依存

- `build-essential` を provides する。`rust/rustup-install` は `requires: ["build-essential"]` で、この kit を必須にしている。`mise/mise` は `integrates: ["build-essential"]` で、この kit の後に実行される

## 注意点

- Go で cgo (`go test -race` や、C のコードを含むパッケージのビルド) を使うときは、Go をどの kit で入れるときも、この kit を kits に入れる。無いと Go は自動で cgo を無効にしてビルドする
- C のライブラリ (`pkg-config` や `lib*-dev`) は入れない
- インストールは sandbox の作成時にだけ動く。runtime では apt のミラーへの接続を許可していないので、sandbox の中で apt でパッケージを追加することはできない
