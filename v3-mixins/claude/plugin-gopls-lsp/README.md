# plugin-gopls-lsp

Claude Code に Go の LSP プラグイン (gopls-lsp) を入れる

## sandbox への変更

- sandbox の作成時に、マーケットプレイス `anthropics/claude-plugins-official` が追加され、`gopls-lsp@claude-plugins-official` が user スコープで入る
- install hook の実行中だけ、`github.com` の `anthropics/claude-plugins-official` の clone (GET / HEAD と `git-upload-pack` への POST) が許可される

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/claude/plugin-gopls-lsp"
```

## 依存

- `claude` (任意): `sbx/claude-mixin` などを kits に入れると、その後に実行される

## 注意点

- gopls は入れない。`go/gopls` や `mise.toml` などで入れる。プラグインは PATH の `gopls` を起動するので、無いと LSP が動かない
- インストールは sandbox の作成時にだけ動く。既存の sandbox のプラグインは更新されない。runtime には GitHub への接続を許可していないので、sandbox の中からの更新もできない
