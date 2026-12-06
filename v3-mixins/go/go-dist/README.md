# go-dist

sandbox の作成中だけ、Go の配布元 (go.dev / dl.google.com) への接続を許可する

## sandbox への変更

- install hook の実行中だけ、`go.dev` と `dl.google.com` への接続が許可される

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: ${{ env.fileDir }}/../v3-mixins/go/go-dist
```

## 依存

- `go-dist` を provides する。`go/go-install` は `requires: ["go-dist"]` で、この kit を必須にしている

## 注意点

- Go は入れない。Go は `go/go-install` で入れる
- runtime では配布元を許可していない。sandbox の中で別のバージョンの Go に切り替えるときは、`go/go-proxy` を kits に入れる (`GOTOOLCHAIN` の自動切り替えは、配布元ではなくモジュールのプロキシから Go を取る)
