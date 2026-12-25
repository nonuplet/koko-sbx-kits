# plugin-rust-analyzer-lsp

Claude Code に Rust の LSP プラグイン (rust-analyzer-lsp) を入れる

## sandbox への変更

- sandbox の作成時に、マーケットプレイス `anthropics/claude-plugins-official` が追加され、`rust-analyzer-lsp@claude-plugins-official` が user スコープで入る
- install hook の実行中だけ、`github.com` の `anthropics/claude-plugins-official` の clone (GET / HEAD と `git-upload-pack` への POST) が許可される

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/claude/plugin-rust-analyzer-lsp"
```

## 依存

- `claude` (任意): `sbx/claude-mixin` などを kits に入れると、その後に実行される

## 注意点

- rust-analyzer は入れない。プラグインは PATH の `rust-analyzer` を起動するので、無いと LSP が動かない
  - `rust/rust-setup` は、ツールチェインのファイルが無いと `minimal` プロファイルで入れるので、rust-analyzer は入らない。`rust-toolchain.toml` の `components` に `rust-analyzer` を書く
  - rustup の `~/.cargo/bin/rust-analyzer` は proxy なので、コンポーネントが入っていなくてもコマンドは見つかる。その場合は起動時に失敗する
- インストールは sandbox の作成時にだけ動く。既存の sandbox のプラグインは更新されない。runtime には GitHub への接続を許可していないので、sandbox の中からの更新もできない
