# dprint-setup

ワークスペースの dprint の設定にあるプラグインを sandbox の作成時にインストールし、外へ接続せずに dprint を使えるようにする

## sandbox への変更

- ワークスペース直下に dprint の設定 (`dprint.json(c)` / `.dprint.json(c)`) があれば、sandbox の作成時に `dprint install` が実行され、プラグインが `~/.cache/dprint` (agent ユーザ) に入る
- `DPRINT_AUTO_INSTALL=0` が設定され、`dprint fmt` / `dprint check` がプラグインを取りに行かなくなる
- インストール用のスクリプトが `/usr/local/lib/sbx-kits/dprint-setup/install.sh` に置かれる
- install hook の実行中だけ、`registry.npmjs.org` と `plugins.dprint.dev` への接続が許可される

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/tools/dprint-setup"
```

## 依存

いずれも任意で、kits に入れるとその後に実行される。dprint 本体はこれらの kit で入れる。

- `mise`: `mise/mise`
- `proto`: `proto/proto`

## 注意点

- dprint 本体は入れない。mise などで入れ、PATH を通しておく。設定ファイルがあるのに dprint が見つからないと、sandbox の作成が失敗する
- 自動で取りに行かないので、sandbox の作成後に設定のプラグインを変えたときは、`dprint install` を実行するまで `dprint fmt` / `dprint check` がエラーになる。runtime ではプラグインの取得元を許可していないので、取得元を別途許可するか、sandbox を作り直す
- `DPRINT_AUTO_INSTALL=0` は dprint 0.66 以降でだけ効く。それより前の dprint は、実行のたびにプラグインの更新を確認しに行く
