# v3-mixins

Kit v3 のmixin集です。

## 新しい mixin を作るとき

`templates/v3-mixin/` を `v3-mixins/<group>/<name>/` にコピーし、`__kit-name__.yaml` を `<name>.yaml` にリネームして、`<...>` を埋める。

- 末端のディレクトリ名 (`<name>`) はリポジトリ全体で一意にする。kit の handle は末端のディレクトリ名だけで決まり、グループ名は含まれないため。
- 使わない項目 (`provides` / `requires` / `integrates` / `args` や README の節) は消す。
- capability の `description` にはユーザに見せる説明を書き、そう設定した理由は yaml のコメントに書く。README には書かない。
