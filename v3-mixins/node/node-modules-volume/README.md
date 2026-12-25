# node-modules-volume

ワークスペースの `node_modules` を、ホストと共有しない volume に置く

## sandbox への変更

- `<projectDir>/<dir>/node_modules` に volume がマウントされる。sandbox の中では、ホストの `node_modules` は見えなくなる
- sandbox の作成時に、volume の中身が空にされ、agent ユーザの所有になる
- pnpm があるときは、pnpm のグローバル設定の `store-dir` が `<projectDir>/<dir>/node_modules/.pnpm-store` (volume の中) に設定される

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/node/node-modules-volume"
    args:
      projectDir: ${{ env.projectDir }}
```

## 引数

| 名前         | 必須 | 既定値 | 説明                                                                                               |
| ------------ | ---- | ------ | -------------------------------------------------------------------------------------------------- |
| `projectDir` | ○    |        | ワークスペースの絶対パス。sbxenv.yaml から `${{ env.projectDir }}` を渡す                          |
| `dir`        |      | `.`    | `node_modules` を置くディレクトリ (`package.json` のあるディレクトリ。`projectDir` からの相対パス) |
| `size`       |      | `4g`   | volume のサイズ (`512m`、`4g` など。単位は必須)。作成後は変更できない                              |

## 依存

いずれも任意で、kits に入れるとその後に実行される。pnpm を入れる kit の後に実行し、pnpm の store を設定する。

- `proto`: `proto/proto`
- `node-install`: `node/node-install`
- `mise`: `mise/mise`
- `node-dist`: `node/node-dist`

## 注意点

- 依存パッケージは入れない。`node/node-setup` などと一緒に使う
- `node_modules` を作るパッケージマネージャ (npm、pnpm、yarn 1、`nodeLinker: node-modules` の yarn 2 以降) で使える。yarn 2 以降の PnP は `node_modules` を作らないので、この kit は効かない。bun はキャッシュと `node_modules` が別のファイルシステムになり、ハードリンクを張れない
- pnpm の store は、この kit の install hook の時点で pnpm が入っているときだけ設定される。sandbox の作成後に pnpm を入れた場合は、`pnpm config set --global store-dir <projectDir>/<dir>/node_modules/.pnpm-store` を手で実行する
- volume は sandbox を削除しても残り、同じ名前で作り直すと付け直される (中身は作成時に空にされる)。`size` を変えるときは、volume を削除してから作り直す。サイズが違うと sandbox の作成が失敗する
- 1 つの sandbox に 1 つしか入れられない。モノレポで `node_modules` が複数のディレクトリにある場合、volume に置かれるのは `dir` の `node_modules` だけ
- direct モード用。volume はホストのパスのまま `<projectDir>/<dir>/node_modules` に置かれる。agent がインストールする `node_modules` とこのパスがずれていると volume は効かず、ホストの `node_modules` に書き込まれる (ずれていてもエラーにはならない)。たとえば次の場合
  - sbxenv.yaml の `workspace` を `projectDir` の下の階層にしたのに、`dir` をそれに合わせていない
  - `node/node-setup` がインストールするディレクトリ (`<workspace>/<dir>`) と `<projectDir>/<dir>` が違う
- sandbox の中で作った git worktree の `node_modules` は volume の外にある。worktree でインストールすると、ホストと共有するディレクトリに書き込まれる
- `projectDir` と `dir` は英数字と `._/-` だけを受け付ける。パスに空白などを含むプロジェクトでは使えない
