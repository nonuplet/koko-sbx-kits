# 開発環境とセットアップ

## 必要なもの

- [Docker Sandboxes (`sbx`)](https://docs.docker.com/ai/sandboxes/): kit の検証と、開発用の sandbox に使う
- [mise](https://mise.jdx.dev/): 開発用のツール (dprint / shellcheck / task) を入れる。バージョンは `mise.toml` で決まる

## セットアップ

ホストで、リポジトリの直下で実行する。`mise.toml` を信頼するか聞かれたら、内容を確認して許可する。

```sh
mise install
mise exec -- task setup
```

`task setup` は、dprint のプラグインを入れ、参照用のドキュメントを `.refs/` に取得する (`task refs:sync`)。

mise をシェルで有効にしていれば、以降の `task` はそのまま実行できる。有効にしていない場合は、`mise exec -- task check` のように実行する。

ホストで Claude Code を使う場合は、mise を有効にしたシェルから起動し、`jq` も入れておく。ファイルの編集後に動く hook (`.claude/settings.json`) が、`dprint` / `shellcheck` / `jq` を使うため。

## 開発用の sandbox

リポジトリの直下で実行すると、`sbxenv.yaml` の構成で sandbox が立ち上がる。

```sh
sbx env run
```

- `mise.toml` のツールと dprint のプラグインは、sandbox の作成時に入る。`task setup` を実行する必要はない。
- `task refs:sync` は sandbox の中でも実行できる。GitHub に接続できないときは、ホストで実行する。
- `mise.toml` / `dprint.json` / `sbxenv.yaml` や、`sbxenv.yaml` で使っている kit を変えたときは、sandbox を作り直すと反映される。

## 変更の確認

```sh
task fmt   # 整形
task check # 整形漏れと shellcheck の確認

# ホストで実行する
sbx kit validate <kitのディレクトリ>
```

`task check` は、PR と `main` への push でも GitHub Actions で実行される (`.github/workflows/check.yaml`)。`sbx kit validate` は実行されないので、kit を変えたときは手元で確認する。

### kit を動かして確認する

`tmp/` (git 管理外) に確認用のディレクトリを作り、`sbxenv.yaml` を置いて `sbx env run` を実行する。kit を相対パスで書くと、手元の変更がそのまま使われる。

```yaml
# tmp/<確認用のディレクトリ>/sbxenv.yaml
schemaVersion: "1"
name: kit-test
agent: shell
workspace: .
kits:
  - docker.io/sbx/shell:1.1.0
  - docker.io/sbx/claude-mixin:2.1.333
  - ../../v3-mixins/<group>/<name>
```

作成済みの sandbox に kit の変更は反映されない。変更するたびに、sandbox を消して作り直す。

```sh
sbx stop kit-test
sbx env rm
sbx env run
```

## 開発用のファイル

- `sbxenv.yaml`: 開発用の sandbox の構成
- `.sbx/`: 開発用の sandbox だけで使う kit。公開用ではない
- `.refs/`: sbx と Kit v3 のドキュメント (git 管理外)。古くなったら `task refs:sync` で更新する
- `.editor-setting-samples/`: 保存時に dprint で整形するための、エディタの設定例。使うものをリポジトリの直下にコピーする
