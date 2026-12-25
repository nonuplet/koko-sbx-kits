# go-docs

sandbox の中から、Go のドキュメント (go.dev) とパッケージのドキュメント (pkg.go.dev) を読めるようにする

## sandbox への変更

- `go.dev` と `pkg.go.dev` への GET / HEAD が許可される

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/go/go-docs"
```

## 注意点

- 取得済みのモジュールのドキュメントは、ネットワークが無くても sandbox の中の `go doc <pkg>` で読める
