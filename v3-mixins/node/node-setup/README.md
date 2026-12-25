# node-setup

ワークスペースの `package.json` の依存パッケージを、プロジェクトのパッケージマネージャでインストールする

## sandbox への変更

- `package.json` があれば、sandbox の作成時に依存パッケージがインストールされる
  - パッケージマネージャは、`packageManager` 引数、`package.json` の `packageManager`、lockfile (`pnpm-lock.yaml` / `yarn.lock` / `bun.lock(b)` / `package-lock.json`) の順に決まり、どれも無ければ npm
  - lockfile があるときは、lockfile を書き換えないコマンド (`npm ci`、`--frozen-lockfile`、`--immutable`) で入れる
- インストール用のスクリプトが `/usr/local/lib/sbx-kits/node-setup/install.sh` に置かれる
- install hook の実行中だけ、`registry.npmjs.org` と `registry.yarnpkg.com` への接続が許可される

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/node/node-setup"
```

## 引数

| 名前             | 必須 | 既定値  | 説明                                                                         |
| ---------------- | ---- | ------- | ---------------------------------------------------------------------------- |
| `packageManager` |      | `auto`  | `auto` / `npm` / `pnpm` / `yarn` / `bun`                                     |
| `dir`            |      | `.`     | `package.json` のあるディレクトリ (ワークスペースからの相対パス)             |
| `ignoreScripts`  |      | `false` | `true` にすると、依存パッケージの `postinstall` などのスクリプトを実行しない |

## 依存

いずれも任意で、kits に入れるとその後に実行される。

- `proto`: `proto/proto`
- `node-install`: `node/node-install`
- `mise`: `mise/mise`
- `node-dist`: `node/node-dist`
- `node-modules-volume`: `node/node-modules-volume`
- `node-modules-bind`: `node/node-modules-bind`

## 注意点

- node もパッケージマネージャも入れない。node と、npm 以外のパッケージマネージャ (pnpm / yarn / bun) は、`node/node-install` や `.prototools` などで別の kit に入れさせる。見つからないと sandbox の作成が失敗する
- node を入れる kit は、PATH を `/etc/sandbox-persistent.sh` に追記している必要がある。install hook はこのファイルを読み込んでから node を探す
- direct モードではワークスペースがホストと共有されるので、ホストの `node_modules` が sandbox (Linux) 用のもので上書きされる。ネイティブモジュールを含むとホストで動かなくなるので、`node/node-modules-volume` か `node/node-modules-bind` で `node_modules` をホストと分ける
- runtime ではレジストリへの接続を許可していない。sandbox の中でパッケージを追加するときは、`node/npm-registry` も kits に入れる
- インストールは sandbox の作成時にだけ動く。lockfile を変えても、既存の sandbox には反映されない
- lockfile は `dir` の直下だけを見る。モノレポでは lockfile のあるディレクトリを `dir` にする
- `dir` のディレクトリがワークスペースに無いと、sandbox の作成が失敗する (`package.json` が無いだけなら、インストールを飛ばす)
