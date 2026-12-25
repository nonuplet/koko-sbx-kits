# github-graphql

GitHub の GraphQL API を許可し、`gh pr create` などを使えるようにする

## sandbox への変更

- `api.github.com/graphql` への POST が許可される

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/github/github-graphql"
```

リポジトリへの git fetch / push や REST の読み取りは、`github/github-repo` もあわせて kits に入れる。

## 注意点

- **トークンには必ず Fine-grained PAT を使う。** GraphQL はパスでリポジトリや操作を絞れないため、この kit を入れると、トークンで操作できるすべてのリポジトリに対して、トークンで許された操作 (作成・編集・削除) ができる
  - `gh auth token` の OAuth トークンや classic PAT は、アカウントのすべてのリポジトリに届くので使わない
  - Fine-grained PAT は対象のリポジトリだけを選び、権限も必要なもの (例: Pull requests / Issues の Read and write、Contents / Metadata の Read) に絞る
  - ホストで `sbx secret set github` に Fine-grained PAT を設定する
- **これを使うときは、 Claude Code の権限設定などで `gh api` を deny にする**。
  - `gh api graphql` で任意のクエリやミューテーションを送れてしまうため、非常に危険。
