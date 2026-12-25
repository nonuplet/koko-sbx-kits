# common

どのプロジェクトでも使う共通の設定を入れる

## sandbox への変更

- ホストの Git の `user.name` / `user.email` が、sandbox 内の Git のグローバル設定に入る

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/common/common"
```

## 注意点

- ホストの Git に `user.name` / `user.email` が無くても sandbox は作られる。その場合 author は設定されない
