# koko-sbx-kits

Docker Sandboxes (sbx) の kit v3 と sbxenv を取り扱うリポジトリ。
今のところ `sbx/claude-mixin` のキットを最初に読み込むことを前提としている。

## sbx の仕様調査

sbx はまだ v1.0 になっておらず、更新が早く、破壊的変更も多い。
基本的な実装は既存のコードを見て進めて構わないが、必要に応じてドキュメントの調査を行う。

以下の作業の場合は、実装前に必ずドキュメントの調査を行うこと。

- 破壊的変更で既存ファイルのままだと動かなくなったとき
- リファクタ・改善を行うとき
- 仕様の調査を求められたとき

### ドキュメント参照先

ドキュメントは `.refs/` に docs 部分だけを clone してあり、ローカルで参照する（git 管理外）。

- `.refs/docker-docs/content/manuals/ai/sandboxes/`
  - Docker Sandbox のドキュメント（docs.docker.com/ai/sandboxes の元ソース）。基本的にはここから参照する
- `.refs/sandbox-kit-spec/`（`README.md`, `docs/`）
  - Docker Sandbox Kit Specification v3。Kit v3 もまだ確定していないため、仕様の変更が多い。新しい `type` などが追加されることもある

`.refs/` の扱い:

- 存在しない・古そうな場合は `task refs:sync` で取得・更新する。sandbox 内からは GitHub に接続できないため、実行はユーザに依頼する（`! task refs:sync`）
- `.refs/` は Read / Grep、または `ls .refs/...` / `grep -r ... .refs/...` のようにパスを引数で渡して参照する。`.refs/` には `cd` しない（相対パスだと ask になり、絶対パスでも作業ディレクトリが移って `.claude/` が作られてしまう）。`git -C` も ask になるため使わない

### その他のドキュメント

`.refs/` に無いドキュメントが必要な場合は WebFetch で取得する。docs.docker.com のページは、URL 末尾に `.md` を付けると Markdown 形式で取得できる。

- [Docker関連ドキュメントの入口](https://docs.docker.com/llms.txt)
  - ここだけ例外的に.txt

## 実装に関するルール

- 新しい mixin を作るときは、`v3-mixins/README.md` の「新しい mixin を作るとき」に従い、`templates/v3-mixin/` から作る。

### 作業後の確認

- ファイル編集後は PostToolUse hook で `dprint fmt` が、`.sh` ならさらに `shellcheck` が自動実行される。問題があれば hook 経由で表示されるので、その場で直す。
- 作業終了時に `task check` を実行する。Bash ツールで書き換えたファイルは hook が走らないので、ここで拾う。
- `sbx kit validate <kitのディレクトリ>` で kit を検証する。
  - sbx の環境下など `sbx` コマンドが無い場合は、作業終了時の案内でコマンドを提示してユーザに依頼する。
- 作業後チェック時の `task check` や `sbx kit validate <kitのディレクトリ>` は、上記の形のまま単体のコマンドで実行する（パイプ・リダイレクトや他のコマンドとの連結をしない）。そうしないと Claude Code の `/sandbox` モードでは `sandbox.excludedCommands` に一致せず、sandbox内で実行されてエラーになる。

## ドキュメントに関するルール

- CLAUDE.md に新しい情報を追記する場合、プロジェクト固有の情報、コードを読んでも分かりづらい内容のみ追加する。一目ですぐわかるような内容や、一般論で説明できる内容は追記しない。
- README.md に新しい情報を追記する場合、使い方、もしくはユーザが開発時に知るべき内容に限り追加する。個々の実装についての詳細な解説や、過去の実装との変更点は書かない。
  - 個々の実装の詳細は、実装されているファイルのコメントに書かれているべき。 README.md は網羅的なドキュメントではない。
  - 過去の実装の差分はリリースノートやコミットメッセージに書くべきであり、README.mdにいちいち書くと肥大化してしまい、読みづらくなる。
  - 例外的に、一般的に違和感のある挙動・開発時にやってはいけない事などは記述する。
