# mise

mise を入れ、ワークスペースの mise の設定 (mise.toml など) にあるツールチェインをインストールする

## sandbox への変更

- `mise` が公式のインストーラで `~/.local/bin` (agent ユーザ) に入り、`~/.local/share/mise/shims` と `~/.local/bin` が PATH に追加される
- ワークスペースの mise の設定ファイルが信頼済みになる (`MISE_TRUSTED_CONFIG_PATHS` にワークスペースが入る)
- sandbox の作成時に、ワークスペースで `mise install` が実行される
- インストール用のスクリプトが `/usr/local/lib/sbx-kits/mise/install.sh` に置かれる
- install hook の実行中だけ、`mise.run`、`mise.jdx.dev`、`mise-versions.jdx.dev`、GitHub (リリースと API)、`tuf-repo-cdn.sigstore.dev` (署名の検証) への接続が許可される

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/mise/mise"
```

## 引数

| 名前      | 必須 | 既定値   | 説明                                                         |
| --------- | ---- | -------- | ------------------------------------------------------------ |
| `version` |      | `latest` | インストールする mise のバージョン (`latest` または `x.y.z`) |

## 依存

- `node-dist` (任意): `node/node-dist` を kits に入れると、その後に実行される
- `build-essential` (任意): `common/build-essential` を kits に入れると、その後に実行される。C コンパイラを使うツール (`go:` / `cargo:` バックエンドなど) を `mise install` で入れるときに入れる
- `mise` を provides する。他の kit は `requires: ["mise"]` / `integrates: ["mise"]` で、この kit の後に実行される。provides のバージョンは mise 本体ではなくこの kit のバージョンなので、mise 本体のバージョンでの制約には使えない

## 注意点

- 許可しているのは GitHub のリリースから取るツール (aqua / github バックエンドなど) の取得元だけ。それ以外から取るツールは、install の network policy でその取得元を許可する kit を kits に入れる (node なら `node/node-dist`)。許可されていないと `mise install` が失敗し、sandbox の作成も失敗する
- runtime では mise 関連の接続を許可していない。sandbox の中で設定を変えて `mise install` するときは、取得元を別途許可する
- `mise install` は sandbox の作成時にだけ動く。設定を変えても、既存の sandbox には反映されない
- 信頼されるのは主ワークスペースだけで、sbxenv の `additionalWorkspaces` は含まれない。additionalWorkspaces 内の mise.toml を使うときは、sandbox の中で `mise trust` する
- ワークスペースの設定ファイルは無条件に信頼される。`[env]` や hooks、tasks も確認なしで動くので、信頼できないリポジトリでは使わない
- `mise activate` ではなく shims で動かすので、mise.toml の `[env]` はシェルには入らず、shims 経由で動くツールにだけ効く
