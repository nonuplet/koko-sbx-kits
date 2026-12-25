# cargo-registry

sandbox の中から、crates.io の index・crate 本体・検索 API への読み取りの接続を許可する

## sandbox への変更

- `index.crates.io` と `static.crates.io` への GET / HEAD が許可される
- `crates.io` の `/api/v1/crates` (`cargo search` が使う検索 API) への GET / HEAD が許可される

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/rust/cargo-registry"
```

## 注意点

- 許可されるのは sandbox の作成後 (runtime) だけ。作成時の `cargo fetch` には、`rust/rust-setup` が自分で接続を許可している
- crates.io の API は検索しか許可しないので、`cargo publish` / `cargo yank` / `cargo owner` は 403 で失敗する
- git の依存や、crates.io 以外のレジストリへの接続は許可しないので、それらの crate は取得できない
