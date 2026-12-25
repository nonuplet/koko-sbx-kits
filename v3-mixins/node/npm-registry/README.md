# npm-registry

sandbox の中から、npm のレジストリへの、パッケージの取得・検索・脆弱性の監査の接続を許可する

## sandbox への変更

- `registry.npmjs.org` と `registry.yarnpkg.com` への GET / HEAD が許可される
- 同じホストの、脆弱性の監査の API (`/-/npm/v1/security/advisories/bulk`) への POST が許可される

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/node/npm-registry"
```

## 注意点

- 許可されるのは sandbox の作成後 (runtime) だけ。作成時の依存パッケージやパッケージマネージャのインストールには、`node/node-setup` や `node/node-install` が自分で接続を許可している
- 書き込みの操作は許可しないので、`npm publish` / `npm unpublish` / `npm dist-tag add` などは失敗する
- npm 以外のレジストリ (GitHub Packages など) や、git・URL で指定した依存への接続は許可しないので、それらのパッケージは取得できない
