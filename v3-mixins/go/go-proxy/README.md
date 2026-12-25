# go-proxy

sandbox の中から、Go のモジュールのプロキシ (proxy.golang.org) とチェックサムのデータベース (sum.golang.org) への読み取りの接続を許可する

## sandbox への変更

- `proxy.golang.org` と `sum.golang.org` への GET / HEAD が許可される
- `storage.googleapis.com` の `/proxy-golang-org-prod/**` への GET / HEAD が許可される

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/go/go-proxy"
```

## 注意点

- 許可されるのは sandbox の作成後 (runtime) だけ。作成時の取得には、`go/go-setup` / `go/gopls` が自分で接続を許可している
- 許可すると、sandbox の中で `go get` / `go install <pkg>@<version>` などで任意のモジュールを取得できるようになる
- Go の自動の切り替え (`GOTOOLCHAIN=auto`) もプロキシから Go を取るので、この kit を入れると、`go.mod` の `toolchain` / `go` の行を書き換えたときに別のバージョンの Go が取得されて動く。sandbox の Go を作成時のままに固定したいときは、この kit を入れない
- プロキシに無いモジュール (private なモジュールなど) は git での直接の取得 (`direct`) になり、接続が許可されていないので失敗する
