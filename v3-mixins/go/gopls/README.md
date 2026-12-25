# gopls

Go の LSP (gopls) の最新版を go install で入れる

## sandbox への変更

- sandbox の作成時に、`golang.org/x/tools/gopls@latest` が `go install` で入る
- `go install` の入れ先 (`GOBIN`、無ければ `$(go env GOPATH)/bin`) が PATH に無ければ追加される
- インストール用のスクリプトが `/usr/local/lib/sbx-kits/gopls/install.sh` に置かれる
- install hook の実行中だけ、`proxy.golang.org`、`sum.golang.org`、`storage.googleapis.com` (プロキシのバケットだけ) への GET / HEAD が許可される

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/go/gopls"
```

## 依存

いずれも任意で、kits に入れるとその後に実行される。

- `go-install`: `go/go-install`
- `mise`: `mise/mise`。`mise.toml` の Go を入れるときは、Go の配布元への接続の許可のため、`go/go-dist` も kits に入れる
- `proto`: `proto/proto` (未検証)

## 注意点

- Go は入れない。`go/go-install` や `mise.toml` などで別の kit に入れさせる。見つからないと sandbox の作成が失敗する
- 入れるのは gopls の最新版だけで、バージョンは選べない。linter や formatter などのプロジェクトで使うツールは、`go.mod` の `tool` の行や `mise.toml` で管理する
- `mise.toml` でも gopls を入れていると、どちらが使われるかが PATH の順で決まる。mise で gopls も管理するときは、この kit を入れない
- ビルドに使う Go は、ワークスペースのルートで `go` を実行したときのもの (`mise.toml` や、`go.mod` の `toolchain` / `go` の行で決まる Go)。gopls がそれより新しい Go を要るときは、その Go もモジュールのプロキシから取得して、それでビルドする (`GOTOOLCHAIN=auto`)
- インストールは sandbox の作成時にだけ動く。既存の sandbox の gopls は更新されない
