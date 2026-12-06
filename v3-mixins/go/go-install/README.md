# go-install

go.dev から Go を入れ、cgo を使うときはビルドツール (build-essential) も入れる

## sandbox への変更

- Go が go.dev の Linux 版で `~/.local/share/go-install` (agent ユーザ) に入り、その `bin` と `~/go/bin` (`go install` で入れたツールの置き場所) が PATH の先頭に追加される
- `cgo` 引数が `true` なら、`build-essential` が apt で入る
- インストール用のスクリプトが `/usr/local/lib/sbx-kits/go-install/install.sh` に置かれる
- install hook の実行中だけ、apt のミラーへの接続が許可される (`go.dev` / `dl.google.com` は `go/go-dist` が許可する)

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: ${{ env.fileDir }}/../v3-mixins/go/go-install
    args:
      version: "1.23" # 省略すると go.work / go.mod に従う
      cgo: "true" # 省略すると build-essential を入れない
```

## 引数

| 名前      | 必須 | 既定値  | 説明                                                                                                                                     |
| --------- | ---- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------- |
| `version` |      | `auto`  | `auto` / `latest` / `1.23` / `1.23.4`。`auto` は go.work / go.mod の `toolchain` の行、`go` の行の順に読み、どちらも無ければ最新の安定版 |
| `dir`     |      | `.`     | `go.mod` のあるディレクトリ (ワークスペースからの相対パス)。`go/go-setup` の `dir` と揃える                                              |
| `cgo`     |      | `false` | `true` にすると、cgo に要る C コンパイラ (`build-essential`) を入れる                                                                    |

## 依存

- `go-dist`: `go/go-dist` も kits に入れる (`go.dev` / `dl.google.com` への接続の許可)
- `go-install` を provides する。`go/go-setup` と `go/go-tools` は `integrates: ["go-install"]` で、この kit の後に実行される

## 注意点

### 一緒に使う kit

- `.prototools` や `mise.toml` で Go を入れる `proto/proto` / `mise/mise` と一緒に使わない。どちらの Go が使われるかが PATH の順で決まり、分かりにくくなる

### Go のバージョン

`version` が `auto` のときは、`dir` からワークスペースのルートまでさかのぼって `go.work` を探し、無ければ `go.mod` を探す。見つかったファイルの行で、次のように決まる。

| 行                                  | 入るもの                                                  |
| ----------------------------------- | --------------------------------------------------------- |
| `toolchain go1.23.4`                | Go 1.23.4                                                 |
| `go 1.22.3` / `go 1.22` (1.21 以降) | Go 1.22 系の最新                                          |
| `go 1.20` など (1.21 より前)        | 最新の安定版 (この頃の `go` の行は言語のバージョンなので) |
| どちらも無い / ファイルが無い       | 最新の安定版                                              |

- ダウンロードした Go は、go.dev の一覧にある sha256 で検証する。署名は検証しない
- `GOTOOLCHAIN` は既定の `auto` のまま。sandbox の中で `go.mod` の `toolchain` / `go` の行を入れた Go より新しくすると、go コマンドがその Go をモジュールのプロキシから取りに行く。`go/go-proxy` が無いと失敗する

### cgo

- `cgo` が `false` だと C コンパイラが無いので、Go は自動で cgo を無効にしてビルドする。`go test -race` や、cgo を使うパッケージ (`mattn/go-sqlite3` など) のビルドは失敗する
- `rust/rustup-install` など、別の kit が `build-essential` を入れていると、`cgo` が `false` でも cgo が有効になる
- network policy は引数で切り替えられないので、`cgo` が `false` でも install hook の実行中は apt のミラーへの接続が許可される

### インストールのタイミング

- インストールは sandbox の作成時にだけ動く。`go.mod` を変えても、既存の sandbox の Go は入れ替わらない
