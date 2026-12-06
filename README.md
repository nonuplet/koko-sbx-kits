# koko-sbx-kits

Docker Sandboxes (`sbx`) の `Kit v3` と `sbxenv`をまとめたリポジトリです。

今のところ `sbx/shell` + `sbx/claude-mixin` のキットをベースにすることを前提にして検証しています。
恐らく codex でも問題なく動くとは思いますが、サポートはしていません。

## ディレクトリ構成

- `examples`: `sbx env` で使える sbxenv ファイル例をまとめたディレクトリ
- `v3-mixins`: Kit v3 の Mixin 集
  - `templates/v3-mixin`: Kit v3 Mixinのテンプレート

## 他のプロジェクトから使う

sbxenv の `kits` に Git の URL を書くと、このリポジトリの mixin を他のプロジェクトから参照できます。
`ref` に使うリビジョン、`dir` に mixin のディレクトリを指定します。

```yaml
kits:
  - docker.io/sbx/shell:1.1.0
  - docker.io/sbx/claude-mixin:2.1.333
  - "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/common/common"
```

`ref=main` にすると、sandbox を作るたびに最新の構成を使います。バージョンを固定したい場合は、コミットの SHA を指定します。

Git のキットは、既定の設定では読み込めません。ホストで一度、`kit.allowedSources` にこのリポジトリを追加しておきます。
この設定はリスト全体を置き換えるので、先に今の値を確認し、残したいソースも一緒に指定してください。

```sh
# 今の値を確認する（既定値は ["docker.io/","dhi.io/"]）
sbx settings get kit.allowedSources

# 既定値にこのリポジトリを追加する場合
sbx settings set kit.allowedSources '["docker.io/","dhi.io/","github.com/nonuplet/koko-sbx-kits"]'
```

作成済みの sandbox は作成時のキットを使い続けます。mixin の更新を反映するには、sandbox を作り直してください。

## 開発時

ドキュメントを参照しやすいように、先にcloneするのがおすすめです。

```sh
task refs:sync
```
