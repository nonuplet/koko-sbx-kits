# proto

proto を入れ、ワークスペースの `.prototools` にあるツールチェインをインストールする

## sandbox への変更

- `xz-utils` が apt で入る
- `proto` が `~/.proto` (agent ユーザ) に入り、`~/.proto/shims` と `~/.proto/bin` が PATH に追加される
- ワークスペース直下に `.prototools` があれば、sandbox の作成時に `proto install` が実行される
- install hook の実行中だけ、apt のミラー、`moonrepo.dev`、GitHub のリリース、`ghcr.io` (プラグイン) への接続が許可される

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/proto/proto"
```

## 引数

| 名前      | 必須 | 既定値   | 説明                                                          |
| --------- | ---- | -------- | ------------------------------------------------------------- |
| `version` |      | `latest` | インストールする proto のバージョン (`latest` または `x.y.z`) |

## 依存

- `node-dist` (任意): `node/node-dist` を kits に入れると、その後に実行される
- `proto` を provides する。他の kit は `requires: ["proto"]` / `integrates: ["proto"]` で、この kit の後に実行される。provides のバージョンは proto 本体ではなくこの kit のバージョンなので、`proto >= x.y.z` のような proto 本体のバージョンでの制約には使えない

## 注意点

- ツール本体の取得元 (`nodejs.org`、`registry.npmjs.org` など) は許可していない。`.prototools` に書いたツールの取得元は、install の network policy でそのホストを許可する kit を kits に入れる (node なら `node/node-dist`)。許可されていないと `proto install` が失敗し、sandbox の作成も失敗する
- runtime では proto 関連の接続を許可していない。sandbox の中で `.prototools` を変えて `proto install` するときは、取得元を別途許可する
- `proto install` は sandbox の作成時にだけ動く。`.prototools` を変えても、既存の sandbox には反映されない
- `.prototools` の `rust` はサポートしていない。proto の Rust プラグインは内部で `rustup` を呼び、`~/.cargo/bin` が PATH に入っている必要がある ([Rust plugin の Caveats](https://github.com/moonrepo/tools/tree/master/tools/rust#caveats)) が、この kit は rustup を入れず、install hook の PATH にも `~/.cargo/bin` を入れていない。Rust は rustup / cargo で管理する
