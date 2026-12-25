# github-docs

GitHub に関連するドキュメントページへのアクセスを許可する

## sandbox への変更

- `docs.github.com` の英語版の記事ページと、記事・ページ一覧・検索の API (`/api/...`)、`/llms.txt` への GET / HEAD が許可される
- `cli.github.com` の `gh` のマニュアル (`/manual` 以下) への GET / HEAD が許可される
- `raw.githubusercontent.com` の `cli/cli` リポジトリのファイルへの GET / HEAD が許可される

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/github/github-docs"
```

## 注意点

- `docs.github.com` は英語版 (`/en/...`) だけ読める。日本語版などの他の言語のページは通らない
