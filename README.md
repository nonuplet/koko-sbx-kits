# koko-sbx-kits

Docker Sandboxes (`sbx`) の `Kit v3` と `sbxenv`をまとめたリポジトリです。

今のところ `docker.io/docker/sbx-kit-claude` のキットをベースにすることを前提にしています。
恐らく codex でも問題なく動くとは思いますが、サポートはしていません。

## ディレクトリ構成

- `envs`: `sbx env` で使える sbxenv ファイルをまとめたディレクトリ
- `v3-mixins`: Kit v3 の Mixin 集

## 開発時

ドキュメントを参照しやすいように、先にcloneするのがおすすめです。

```sh
task refs:sync
```
