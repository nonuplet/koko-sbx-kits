# rust-toolchain-registry

sandbox の中から、Rust のツールチェインの配布元 (static.rust-lang.org) への接続を許可する

## sandbox への変更

- `static.rust-lang.org` への GET / HEAD が許可される

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/rust/rust-toolchain-registry"
```

## 注意点

- 許可されるのは sandbox の作成後 (runtime) だけ。作成時のツールチェインの取得には、`rust/rust-setup` が自分で接続を許可している
- 許可すると、sandbox の中で rustup がツールチェインを取得できるようになる。`rustup toolchain install` / `rustup component add` / `rustup target add` / `rustup self update` に加え、`rust-toolchain.toml` を書き換えたときの rustup の自動インストールも通る。sandbox のツールチェインを作成時のままに固定したいときは、この kit を入れない
