# github-repo-readonly

指定した GitHub リポジトリの読み取り (git clone / fetch と REST API の読み取り) だけを許可する

## sandbox への変更

- `github.com` の指定したリポジトリへの git clone / fetch (smart HTTP) と、Web ページへの GET / HEAD が許可される
- `raw.githubusercontent.com` の指定したリポジトリのファイルへの GET / HEAD が許可される
- `api.github.com` の `/repos/<owner>/<name>` 以下への GET / HEAD が許可される

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/github/github-repo-readonly"
    args:
      repo: <owner>/<name>
```

複数のリポジトリを許可するときは、`repo` を変えて kits に並べる。

## 引数

| 名前   | 必須 | 既定値 | 説明                                            |
| ------ | ---- | ------ | ----------------------------------------------- |
| `repo` | ○    |        | 読み取りを許可するリポジトリ (`<owner>/<name>`) |

## 注意点

- 読み取りに絞っているのはこの kit が開ける通信だけ。`github/github-repo` で同じリポジトリを許可したり、`github/github-graphql` を入れたりすると、トークンの権限の範囲で書き込める
- 認証は kit では行わない。private リポジトリを読むには、ホストで `sbx secret set github` を設定しておく
- GraphQL は許可していないので、`gh pr view` / `gh issue view` など GraphQL を使う `gh` のコマンドは失敗する
- git は HTTPS (`https://github.com/<owner>/<name>` または末尾 `.git`) だけ通る。SSH の remote は使えない
