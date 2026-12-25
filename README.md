# koko-sbx-kits

Docker Sandboxes (`sbx`) の `Kit v3` と `sbxenv`をまとめたリポジトリです。
個人で作っている非公式のもので、Docker 公式とは関係ありません。

今のところ `sbx/shell` + `sbx/claude-mixin` のキットをベースにすることを前提にして検証しています。
恐らく codex でも問題なく動くとは思いますが、サポートはしていません。

各Kitは、実装時の sbx の最新版で検証しています。Kit v3はまだexperimentalなので、古いバージョンだと動かなかったり、意図しない挙動が起きる可能性があります。最新版で動かない場合は可能な限り対応します。
またクラウドのsbxは複数の capabilities の挙動が違うため、サポートしていません。

不具合の報告や修正は、Issue / PR で受け付けています。

kit によっては、sandbox から接続できる先が増えます。使う前に、各 mixin の README の「sandbox への変更」の節で内容を確認してください。

## ディレクトリ構成

- `examples`: `sbx env` で使える sbxenv ファイル例をまとめたディレクトリ
- `v3-mixins`: Kit v3 の Mixin 集
- `templates/v3-mixin`: Kit v3 Mixinのテンプレート
- `docs`: このリポジトリの開発者向けのドキュメント

## 他のプロジェクトから使う

sbxenv の `kits` に Git の URL を書くと、このリポジトリの mixin を他のプロジェクトから参照できます。
`ref` に使うリビジョン、`dir` に mixin のディレクトリを指定します。

```yaml
kits:
  - docker.io/sbx/shell:1.1.0
  - docker.io/sbx/claude-mixin:2.1.333
  - "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/common/common"
```

mixin の一覧は [v3-mixins/README.md](v3-mixins/README.md) に、組み合わせた例は [examples](examples/README.md) にあります。

Git のキットは、既定の設定では読み込めません。ホストで一度、`kit.allowedSources` にこのリポジトリを追加しておきます。
この設定はリスト全体を置き換えるので、先に今の値を確認し、残したいソースも一緒に指定してください。

```sh
# 今の値を確認する（既定値は ["docker.io/","dhi.io/"]）
sbx settings get kit.allowedSources

# 既定値にこのリポジトリを追加する場合
sbx settings set kit.allowedSources '["docker.io/","dhi.io/","github.com/nonuplet/koko-sbx-kits"]'
```

### バージョンの指定

`ref` には `main` かタグを指定します。基本は `main` です。

- `ref=main`: sandbox を作るときに、最新の構成を使います。
- `ref=v0.1.0` のようなタグ: その版に固定します。`ref` は mixin ごとに指定できますが、関連する mixin どうし（各 mixin の README の「依存」の節にあるもの）は、同じタグにそろえてください。

タグの番号は、`sbxenv.yaml` の修正が必要になり得る変更では真ん中（`v0.1.3` → `v0.2.0`）、それ以外の変更では最後（`v0.1.3` → `v0.1.4`）が上がります。変わった mixin と `sbxenv.yaml` の直し方は、[Releases](https://github.com/nonuplet/koko-sbx-kits/releases) に書きます。

`main` が更新されても、作成済みの sandbox は作成時のキットを使い続けます。mixin の更新を反映するには、sandbox を作り直してください。

作成済みの sandbox がある状態で `sbxenv.yaml` の `ref` を書き換えると、`sbx env run` で変更の確認が出ます。承認しないと起動しませんが、承認しても sandbox は消えません。変更は、次に作り直したときに反映されます。

## kit の依存

一部の mixin は、ほかの mixin を必須にしています（`requires`）。必須の mixin を kits に入れ忘れると、sandbox の作成が次のようなエラーで失敗します。

```
- .../v3-mixins/rust/rustup-install requires "build-essential" but nothing in the set provides it; add a kit that provides com.docker.kit/build-essential
```

`com.docker.kit/` は、名前空間の無い名前に付く既定の名前空間で、エラーでは名前が正規化されて表示されるだけです。Docker の公式の kit が必要なわけではありません。
その名前を provides する mixin（この例では `common/build-essential`）を kits に追加してください。どの mixin が必要かは、各 mixin の README の「依存」の節に書いてあります。

## 開発時

- [開発環境とセットアップ](docs/development.md)
- [新しい mixin を作るとき](docs/creating-mixins.md)
- [タグの付け方](docs/releasing.md)
