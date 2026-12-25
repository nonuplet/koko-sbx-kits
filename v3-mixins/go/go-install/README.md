# go-install

go.dev から Go を入れる

## sandbox への変更

- Go が go.dev の Linux 版で `~/.local/share/go-install` (agent ユーザ) に入り、その `bin` と `~/go/bin` (`go install` で入れたツールの置き場所) が PATH の先頭に追加される
- インストール用のスクリプトが `/usr/local/lib/sbx-kits/go-install/install.sh` に置かれる

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/go/go-install"
    args:
      version: "1.23" # 省略すると go.work / go.mod に従う
```

## 引数

| 名前      | 必須 | 既定値 | 説明                                                                                                                                          |
| --------- | ---- | ------ | --------------------------------------------------------------------------------------------------------------------------------------------- |
| `version` |      | `auto` | `auto` / `latest` / `1.23` / `1.23.4` / `1.25rc1`。`auto` は go.work / go.mod の `toolchain` の行と `go` の行に従う (下の「Go のバージョン」) |
| `dir`     |      | `.`    | `go.mod` のあるディレクトリ (ワークスペースからの相対パス)。`go/go-setup` の `dir` と揃える                                                   |

## 依存

- `go-dist`: `go/go-dist` も kits に入れる (`go.dev` / `dl.google.com` への接続の許可)
- `go-install` を provides する。`go/go-setup` と `go/gopls` は `integrates: ["go-install"]` で、この kit の後に実行される

## 注意点

### 一緒に使う kit

- `.prototools` や `mise.toml` で Go を入れる `proto/proto` / `mise/mise` と一緒に使わない。どちらの Go が使われるかが PATH の順で決まり、分かりにくくなる

### Go のバージョン

`version` が `auto` のときは、`dir` からワークスペースのルートまでさかのぼって `go.work` を探し、無ければ `go.mod` を探す。見つかったファイルの行で、次のように決まる。

| 行                                  | 入るもの         |
| ----------------------------------- | ---------------- |
| `toolchain go1.23.4`                | Go 1.23.4        |
| `go 1.22.3` / `go 1.22` (1.21 以降) | Go 1.22 系の最新 |
| `go 1.20` など (1.21 より前)        | 最新の安定版     |
| どちらも無い / ファイルが無い       | 最新の安定版     |

- `toolchain` の行が `go` の行より古いとき (`go 1.24.0` と `toolchain go1.23.2` など) は、go コマンドと同じく新しいほうの `go` の行に従う

- ダウンロードした Go は、go.dev の一覧にある sha256 で検証する。署名は検証しない
- `GOTOOLCHAIN` は既定の `auto` のまま。sandbox の中で `go.mod` の `toolchain` / `go` の行を入れた Go より新しくすると、go コマンドがその Go をモジュールのプロキシから取りに行く。`go/go-proxy` が無いと失敗する

### cgo

- C コンパイラは入れない。cgo (`go test -race` や、`mattn/go-sqlite3` などの C のコードを含むパッケージのビルド) を使うときは、`common/build-essential` を kits に入れる
- C コンパイラが無いと、Go は自動で cgo を無効にしてビルドする。逆に、cgo を使うつもりが無くても `common/build-essential` があると cgo が有効になる (`rust/rustup-install` を入れたときなど)

### インストールのタイミング

- インストールは sandbox の作成時にだけ動く。`go.mod` を変えても、既存の sandbox の Go は入れ替わらない
