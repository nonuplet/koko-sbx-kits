# github-repo

指定した GitHub リポジトリへの git fetch / push と REST API の読み取りを許可する

## sandbox への変更

- `github.com` の指定したリポジトリへの git fetch / push (smart HTTP) が許可される
- `api.github.com` の `/repos/<owner>/<name>` 以下への GET / HEAD が許可される

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/github/github-repo"
    args:
      repo: <owner>/<name>
```

複数のリポジトリを許可するときは、`repo` を変えて kits に並べる。

## 引数

| 名前   | 必須 | 既定値 | 説明                                  |
| ------ | ---- | ------ | ------------------------------------- |
| `repo` | ○    |        | 許可するリポジトリ (`<owner>/<name>`) |

## 注意点

- 認証は kit では行わない。private リポジトリや push には、ホストで `sbx secret set github` を設定しておく
- push できる範囲はトークンの権限で決まる。ブランチの保護などはトークンや GitHub 側で設定する
- GraphQL (`api.github.com/graphql`) は許可していない。`gh pr create` / `gh pr view` など GraphQL を使う `gh` のコマンドは失敗する。使うときは `github/github-graphql` も kits に入れる
- git は HTTPS (`https://github.com/<owner>/<name>` または末尾 `.git`) だけ通る。SSH の remote は使えない
