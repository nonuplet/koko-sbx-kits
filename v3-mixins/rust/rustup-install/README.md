# rustup-install

rustup を入れる

## sandbox への変更

- `rustup` が公式のインストーラで `~/.cargo` / `~/.rustup` (agent ユーザ) に入り、`~/.cargo/bin` が PATH に追加される
- インストール用のスクリプトが `/usr/local/lib/sbx-kits/rustup-install/install.sh` に置かれる
- install hook の実行中だけ、`sh.rustup.rs`、`static.rust-lang.org` への接続が許可される

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/rust/rustup-install"
```

## 依存

- `build-essential`: `common/build-essential` も kits に入れる (Rust のビルドに使うリンカ)
- `rustup-install` を provides する。`rust/rust-setup` は `requires: ["rustup-install"]` で、この kit の後に実行される

## 注意点

- ツールチェインは入れない。`rust/rust-setup` と一緒に使う
