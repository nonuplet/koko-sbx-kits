# proto-node

proto で Node.js (`.prototools` の `node`) を入れて動かせるようにする

## sandbox への変更

- `libatomic1` が apt で入る (proto が入れる nodejs.org の Linux 版の node が必要とする)
- install hook の実行中だけ、`nodejs.org` と apt のミラーへの接続が許可される

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: ${{ env.fileDir }}/../v3-mixins/proto/proto-node
```

## 依存

- `proto`: `proto/proto` も kits に入れる
- `proto-node` を provides する。`node/node-setup` は `integrates: ["proto-node"]` で、この kit の後に実行される

## 注意点

- node は入れない。node のバージョンは `.prototools` に書き、`proto/proto` の `proto install` で入る
- runtime では `nodejs.org` を許可していない。sandbox の中で別のバージョンの node を入れるときは、`nodejs.org` を別途許可する
