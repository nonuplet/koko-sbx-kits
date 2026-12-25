# go-vulndb

sandbox の中から、govulncheck が使う Go の脆弱性データベース (vuln.go.dev) への読み取りの接続を許可する

## sandbox への変更

- `vuln.go.dev` への GET / HEAD が許可される

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/go/go-vulndb"
```

## 注意点

- govulncheck は入れない。`go.mod` の `tool` の行 (`go get -tool golang.org/x/vuln/cmd/govulncheck`) か、`mise.toml` の `go:` バックエンドで入れる
- govulncheck はモジュールのソースを読んで調べるので、依存モジュールが取得済みである必要がある (`go/go-setup`)
