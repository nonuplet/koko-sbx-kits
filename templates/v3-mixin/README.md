# <name>

<kit の description と同じ1文>

## sandbox への変更

<!-- 何が、どう変わるかを書く。例:
- `proto` が `/opt/proto` に入り、PATH に追加される
- `registry.npmjs.org` への GET / HEAD が許可される
- `<workspace>/node_modules` に volume がマウントされる
-->

- <何が、どう変わるか>

## 使い方

<!-- この kit だけを書く。依存先の kit はここに並べず「依存」の節に書く -->

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/<group>/<name>"
```

<!-- 以下の節は、該当するときだけ残す -->

## 引数

<!-- args の各項目を書く。例:
| 名前   | 必須 | 既定値 | 説明                         |
| ------ | ---- | ------ | ---------------------------- |
| `port` | ○    |        | ホストに公開するポート番号   |
| `size` |      | `4g`   | volume のサイズ。作成後は変更できない |
-->

| 名前 | 必須 | 既定値 | 説明 |
| ---- | ---- | ------ | ---- |
|      |      |        |      |

## 依存

<!-- requires / integrates の各項目と、それを provides する kit のパスを書く。例:
- `proto`: `proto/proto` も kits に入れる
- `node-modules-volume` (任意): `node/node-modules-volume` を kits に入れると、その後に実行される
-->

- `<requires の名前>`: `<group>/<name>` も kits に入れる
- `<integrates の名前>` (任意): `<group>/<name>` を kits に入れると、その後に実行される

## 注意点

<!-- 使うときに知っておくべき挙動や、やってはいけないことを書く。例:
- ホストの Git に `user.name` / `user.email` が無くても sandbox は作られる。その場合 author は設定されない
- volume は sandbox を削除しても残る。サイズを変えるときは volume を削除してから作り直す
-->

- <使うときに知っておくべき挙動>
