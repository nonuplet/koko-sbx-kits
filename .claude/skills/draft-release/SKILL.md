---
name: draft-release
description: 前回のリリースから変わった kit を調べ、破壊的変更があるかを判断して、次のバージョンを提案する。GitHub の Release に貼り付ける説明の下書きも作る。「リリースしたい」「タグを切りたい」「Release の説明を書いて」と頼まれたときに使う。タグの作成や Release の公開はしない。
allowed-tools:
  - Bash(git status *)
  - Bash(git tag --list *)
  - Bash(git log *)
  - Bash(git diff *)
  - Bash(task kits:changed)
---

## 今の状態

ブランチとコミットしていない変更:

!`git status --short --branch`

手元にあるタグ (新しい順):

!`git tag --list "v*" --sort=-version:refname`

## 手順

番号の付け方と「互換性が無い」の基準は `docs/releasing.md`、説明の形は `templates/release-notes.md` に従う。先に両方を読む。

タグの作成・push・Release の公開はしない。書き込むのは `tmp/` の下書きだけにする。

1. **`main` が最新かを確かめる**
   - `main` にいなければ、切り替えてよいかをユーザに聞く。
   - `git fetch origin main --tags` で、`main` とタグを最新にする。`HEAD` と `origin/main` がずれていたら、そのまま進めずにユーザに伝える。
   - 接続できなければ、ユーザにホストで `git pull` と `git fetch --tags` を実行してもらう。GitHub の画面で作ったタグは、取得するまで手元に無い。
2. **変わった kit を出す**
   - タグが 1 つも無ければ、最初のリリースとして扱う (`task kits:changed` は比べる相手が無くエラーになるので、実行しない)。番号は `v0.1.0` にして、kit は並べず、mixin の一覧 (`v3-mixins/README.md`) へのリンクだけを書き、5 に進む。リンクは、そのタグの版を指すようにする。
   - タグがあれば、`task kits:changed` を実行する。何も出なければ、新しいタグは要らないと伝えて終わる。
3. **kit ごとに変更を読む**
   - 一覧の kit を 1 つずつ、`git diff <前のタグ> HEAD -- v3-mixins/<group>/<name>` で読む。理由が分からなければ `git log <前のタグ>..HEAD -- v3-mixins/<group>/<name>` を見る。コミットメッセージだけで判断しない。
   - 「互換性が無い」「追加」「その他」に分ける。迷うものは、理由を付けてユーザに聞く。
   - 改名・移動した kit は、消えた kit と増えた kit の両方が一覧に出る。1 つの変更としてまとめ、互換性が無い変更にする。
4. **番号を決める**
   - 互換性の無い変更が 1 つでもあれば真ん中を、無ければ最後の番号を上げる。
   - 互換性の無い変更と、それより前に入った修正が混ざっているときは、修正だけのタグを先に切れるコミットがあるかを調べ、あればユーザに提案する。
5. **下書きを書く**
   - `tmp/release-notes-<番号>.md` に書く。該当しない節と、テンプレートのコメントは消す。
   - 使う側が読んで分かるように、実装の説明ではなく、何が変わり、何をすればよいかを書く。互換性の無い変更には、`sbxenv.yaml` の直し方を必ず書く。
   - 「確認した環境」の sbx のバージョンは推測せず、分からなければ `<sbx version で出るバージョン>` のまま残す。
   - 2 の一覧の kit がすべて下書きにあるかを、最後に照らし合わせる。

## 報告

- 番号と、そう決めた理由
- 下書きのパスと中身
- ユーザが手でやること: sbx のバージョンを埋めること、<https://github.com/nonuplet/koko-sbx-kits/releases/new> でタグを作り、下書きを貼り付けて公開すること
