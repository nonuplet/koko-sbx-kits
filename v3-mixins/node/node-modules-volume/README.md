# node-modules-volume

ワークスペースの `node_modules` を、ホストと共有しない volume に置く

## sandbox への変更

- `<workspace>/<dir>/node_modules` に volume がマウントされる。sandbox の中では、ホストの `node_modules` は見えなくなる
- sandbox の作成時に、volume の中身が空にされ、agent ユーザの所有になる
- volume に置いた `node_modules` で pnpm が動くよう、pnpm の store が `<workspace>/<dir>/node_modules/.pnpm-store` になる (`~/.config/pnpm/config.yaml` と `~/.config/pnpm/rc` に書く)

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: ${{ env.fileDir }}/../v3-mixins/node/node-modules-volume
    args:
      projectDir: ${{ env.projectDir }}
```

## 引数

| 名前         | 必須 | 既定値 | 説明                                                                                                |
| ------------ | ---- | ------ | --------------------------------------------------------------------------------------------------- |
| `projectDir` | ○    |        | ワークスペースの絶対パス。sbxenv.yaml から `${{ env.projectDir }}` を渡す                           |
| `dir`        |      | `.`    | `node_modules` を置くディレクトリ (`package.json` のあるディレクトリ。ワークスペースからの相対パス) |
| `size`       |      | `4g`   | volume のサイズ (`512m`、`4g` など)。作成後は変更できない                                           |

## 依存

- `node-modules-volume` を provides する。`node/node-setup` は `integrates: ["node-modules-volume"]` で、この kit の後に実行される

## 注意点

- 依存パッケージは入れない。`node/node-setup` などと一緒に使う
- 対応しているのは npm と pnpm だけ。yarn 2 以降の PnP は `node_modules` を作らないので、この kit は効かない。bun はキャッシュと `node_modules` が別のファイルシステムになり、ハードリンクを張れない
- volume は sandbox を削除しても残り、同じ名前で作り直すと付け直される (中身は作成時に空にされる)。`size` を変えるときは、volume を削除してから作り直す。サイズが違うと sandbox の作成が失敗する
- 1 つの sandbox に 1 つしか入れられない。モノレポで `node_modules` が複数のディレクトリにある場合、volume に置かれるのは `dir` の `node_modules` だけ
- direct モード用。`projectDir` (ホストのパス) とワークスペースの sandbox 内のパスが一致する前提で、volume をそこに置く
- `projectDir` と `dir` は英数字と `._/-` だけを受け付ける。パスに空白などを含むプロジェクトでは使えない
