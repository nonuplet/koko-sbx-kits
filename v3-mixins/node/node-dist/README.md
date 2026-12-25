# node-dist

proto や mise が nodejs.org から Node.js を入れて動かせるようにする

## sandbox への変更

- `libatomic1` が apt で入る (nodejs.org の Linux 版の node が必要とする)
- install hook の実行中だけ、`nodejs.org` と apt のミラーへの接続が許可される

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/node/node-dist"
```

## 依存

- `node-dist` を provides する。`proto/proto`、`mise/mise`、`node/node-setup`、`node/node-modules-volume`、`node/node-modules-bind` は `integrates: ["node-dist"]`、`node/node-install` は `requires: ["node-dist"]` で、この kit の後に実行される

## 注意点

- node は入れない。node は `node/node-install`、または proto や mise の設定 (`.prototools`、`mise.toml` など) に書いて `proto/proto` や `mise/mise` の install で入れる
- runtime では `nodejs.org` を許可していない。sandbox の中で別のバージョンの node を入れるときは、`nodejs.org` を別途許可する
