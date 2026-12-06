# go-tools

gopls などの Go のツールを go install で入れる

## sandbox への変更

- `packages` 引数のパッケージが、sandbox の作成時に `go install` で入る (既定は gopls)
- `go install` の入れ先 (`GOBIN`、無ければ `$(go env GOPATH)/bin`) が PATH に無ければ追加される
- インストール用のスクリプトが `/usr/local/lib/sbx-kits/go-tools/install.sh` に置かれる
- install hook の実行中だけ、`proxy.golang.org`、`sum.golang.org`、`storage.googleapis.com` (プロキシのバケットだけ) への GET / HEAD が許可される

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: ${{ env.fileDir }}/../v3-mixins/go/go-tools
    args:
      packages: golang.org/x/tools/gopls@latest,golang.org/x/vuln/cmd/govulncheck@latest
```

## 引数

| 名前       | 必須 | 既定値                            | 説明                                                                               |
| ---------- | ---- | --------------------------------- | ---------------------------------------------------------------------------------- |
| `packages` |      | `golang.org/x/tools/gopls@latest` | `go install` するパッケージをカンマ区切りで並べる。`@version` が無ければ `@latest` |

`packages` の例:

| ツール        | パッケージ                                                      |
| ------------- | --------------------------------------------------------------- |
| gopls         | `golang.org/x/tools/gopls@latest`                               |
| govulncheck   | `golang.org/x/vuln/cmd/govulncheck@latest`                      |
| staticcheck   | `honnef.co/go/tools/cmd/staticcheck@latest`                     |
| golangci-lint | `github.com/golangci/golangci-lint/v2/cmd/golangci-lint@latest` |

## 依存

いずれも任意で、kits に入れるとその後に実行される。

- `go-install`: `go/go-install`
- `proto`: `proto/proto`
- `mise`: `mise/mise`

## 注意点

- Go は入れない。`go/go-install` や `.prototools`、`mise.toml` などで別の kit に入れさせる。見つからないと sandbox の作成が失敗する
- ビルドに使う Go は、ワークスペースのルートで `go` を実行したときのもの (`.prototools` / `mise.toml` や、`go.mod` の `toolchain` / `go` の行で決まる Go)。`go install` 自体はホームのディレクトリで実行するので、ワークスペースの `go.mod` の依存や `replace` は使わない
- `go.mod` の `tool` の行のツールは `go/go-setup` が依存として取得するので、`go tool <name>` で使う
- ツールがビルドに使う Go より新しい Go を要るときは、その Go もモジュールのプロキシから取得して、それでビルドする (`GOTOOLCHAIN=auto`)
- golangci-lint は、公式には `go install` ではなくバイナリでの導入を勧めている。`go install` で入れると、ビルドに使った Go によって動作が変わることがある
- runtime ではモジュールのプロキシへの接続を許可していない。sandbox の中でツールを追加するときは、`go/go-proxy` も kits に入れる
- インストールは sandbox の作成時にだけ動く。`packages` を変えても、既存の sandbox には反映されない
