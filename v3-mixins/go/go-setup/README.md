# go-setup

ワークスペースの go.mod / go.work の依存モジュールを取得する

## sandbox への変更

- `<workspace>/<dir>` に `go.mod` か `go.work` があれば、sandbox の作成時に `go mod download` で依存モジュールが `~/go/pkg/mod` (agent ユーザ) に取得される
  - `go.mod` / `go.work` の `toolchain` / `go` の行が入っている Go より新しければ、その Go も取得される (`GOTOOLCHAIN=auto`)
- インストール用のスクリプトが `/usr/local/lib/sbx-kits/go-setup/install.sh` に置かれる
- install hook の実行中だけ、`proxy.golang.org`、`sum.golang.org`、`storage.googleapis.com` (プロキシのバケットだけ) への GET / HEAD が許可される

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/go/go-setup"
```

## 引数

| 名前  | 必須 | 既定値 | 説明                                                                          |
| ----- | ---- | ------ | ----------------------------------------------------------------------------- |
| `dir` |      | `.`    | `go.mod` (または `go.work`) のあるディレクトリ (ワークスペースからの相対パス) |

## 依存

いずれも任意で、kits に入れるとその後に実行される。

- `go-install`: `go/go-install`
- `mise`: `mise/mise`。`mise.toml` の Go を入れるときは、Go の配布元への接続の許可のため、`go/go-dist` も kits に入れる
- `proto`: `proto/proto` (未検証)

## 注意点

### Go を入れる kit

- Go は入れない。`go/go-install` や `mise.toml` などで別の kit に入れさせる。見つからないと sandbox の作成が失敗する
- Go を入れる kit は、PATH を `/etc/sandbox-persistent.sh` に追記している必要がある。install hook はこのファイルを読み込んでから go を探す
- `mise.toml` の `go:` バックエンドのツール (`"go:golang.org/x/vuln/cmd/govulncheck"` など) は、mise が `go install` で入れる。そのときのモジュールのプロキシへの接続は、この kit (または `go/gopls`) の install の許可で通る

### 取得するモジュール

- 取得するのはモジュールのプロキシ (`proxy.golang.org`) にあるモジュールだけ。private なモジュールなど、プロキシに無いモジュールは git での直接の取得 (`direct`) になり、接続が許可されていないので失敗し、sandbox の作成も失敗する
- `go mod download` は取得だけで、ビルドはしない
- `dir` に `vendor/modules.txt` があるとき (`go mod vendor` / `go work vendor` の後) は、取得を飛ばす

### `dir`

- 扱えるのは 1 つの `dir` だけ。モノレポで、別々のモジュールが複数あるときは、`go.work` のあるディレクトリか、1 つを選ぶ
- `dir` のディレクトリがワークスペースに無いと、sandbox の作成が失敗する (`go.mod` / `go.work` が無いだけなら、取得を飛ばす)

### 取得のタイミングと runtime

- 取得は sandbox の作成時にだけ動く。`go.mod` を変えても、既存の sandbox には反映されない
- runtime ではモジュールのプロキシへの接続を許可していない。sandbox の中で `go get` などをするときは、`go/go-proxy` も kits に入れる
