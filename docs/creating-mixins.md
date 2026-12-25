# 新しい mixin を作るとき

`templates/v3-mixin/` を `v3-mixins/<group>/<name>/` にコピーし、`__kit-name__.yaml` / `__kit-name__.dockerfile` を `<name>.yaml` / `<name>.dockerfile` にリネームして、`<...>` を埋める。

- 末端のディレクトリ名 (`<name>`) はリポジトリ全体で一意にする。kit の handle は末端のディレクトリ名だけで決まり、グループ名は含まれないため。
- `v3-mixins/README.md` の「一覧」に足す。
- 使わない項目 (`provides` / `requires` / `integrates` / `args` や README の節) は消す。
- イメージに入れるファイルが無い kit では `<name>.dockerfile` を消す。ファイルを入れるときは descriptor の `build:` を使わず `<name>.dockerfile` に書く。ファイルの有無で、build が走る kit かどうかを見分けられるようにするため。
- lifecycle の hook のコマンドが長くなったら、スクリプトに分けて `<name>.dockerfile` で `/usr/local/lib/sbx-kits/<name>/` に入れ、hook からは args を argv で渡して呼ぶ。argv の要素は `"--name=${{ kit.args.name }}"` の形にする。値だけの `"${{ kit.args.name }}"` は展開後に型が変わり (`false` は bool、`123` は整数)、command が文字列のリストでなくなって validate で弾かれる。
- descriptor のコメントにも `${{ kit.args.<name> }}` を書かない。コメントの中もビルドで展開され、宣言していない名前だとエラーになる。
- capability の `description` にはユーザに見せる説明を書き、そう設定した理由は yaml のコメントに書く。README には書かない。
