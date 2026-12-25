# node-modules-bind

ワークスペースの `node_modules` に、ホストと共有しない sandbox の中のディレクトリをバインドマウントする

## sandbox への変更

- `<workspace>/<dir>/node_modules` に、`/var/lib/sbx-kits/node-modules-bind/<dir>/node_modules` がバインドマウントされる。sandbox の中では、ホストの `node_modules` は見えなくなる
  - sandbox の作成時と、起動のたびにバインドされる
- バインドに使う `mount` コマンドが apt で入る。インストール中だけ、`deb.debian.org` と `dhi.io` への接続が許可される
- pnpm があるときは、pnpm のグローバル設定の `store-dir` が `<workspace>/<先頭の dir>/node_modules/.pnpm-store` (バインドの中) に設定される

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/node/node-modules-bind"
```

## 引数

| 名前   | 必須 | 既定値 | 説明                                                                                                        |
| ------ | ---- | ------ | ----------------------------------------------------------------------------------------------------------- |
| `dirs` |      | `.`    | `node_modules` を置くディレクトリ (ワークスペースからの相対パス) のカンマ区切り。pnpm の store は先頭に置く |

## 依存

いずれも任意で、kits に入れるとその後に実行される。pnpm を入れる kit の後に実行し、pnpm の store を設定する。

- `proto`: `proto/proto`
- `node-install`: `node/node-install`
- `mise`: `mise/mise`
- `node-dist`: `node/node-dist`

## 注意点

### 使える環境

- 依存パッケージは入れない。`node/node-setup` などと一緒に使う
- `node_modules` を作るパッケージマネージャ (npm、pnpm、yarn 1、`nodeLinker: node-modules` の yarn 2 以降) で使える。yarn 2 以降の PnP は `node_modules` を作らないので、この kit は効かない。bun はキャッシュと `node_modules` が別のマウントになり、ハードリンクを張れない
- `node/node-modules-volume` と同じディレクトリに使わない
- ワークスペースの無い sandbox では何もしない

### バインドされるディレクトリ

- `dirs` のディレクトリがワークスペースに無いときは、そのディレクトリのバインドを飛ばす (エラーにはならない)
- ホストの `node_modules` がシンボリックリンクのときは、リンク先にバインドされる。リンク先が sandbox から見えない (ワークスペースの外を指している) か、リンク先のディレクトリがまだ無いと、`mkdir` が `File exists` で失敗し、sandbox の作成が失敗する

### ホストの `node_modules` に書き込まれる場合

次の場合はバインドされていない `node_modules` に書き込むので、ホストと共有するディレクトリに書き込まれる。

- `dirs` に無いディレクトリ。モノレポでは、`node_modules` ができるディレクトリをすべて並べる
- sandbox の中で作った git worktree
- stop / start の直後。sbx では startup hook は agent と並行して動くので、バインドが付く前に agent が書き込むことがある。起動の直後にインストールやビルドを実行させない

### `node_modules` の中身が消える場合

- 中身は sandbox の中に置かれ、stop / start では残り、sandbox の削除で消える
- kit の更新などで sandbox が再作成されたときも消え、install hook は動き直さないので、依存パッケージを手でインストールし直す。apt で入れた `mount` も消えるので、再作成した sandbox は起動時のバインドに失敗する。作り直すときは、sandbox を削除してから作成する
- `node_modules` はマウントポイントなので、`rm -rf node_modules` は `Device or resource busy` で失敗する (中身は消える)。空にするときは `find node_modules -mindepth 1 -delete` を使う

### pnpm の store

- store は `node_modules` の中にあるので、`node_modules` を空にすると一緒に消え、次のインストールですべてのパッケージを取得し直す
- store は、この kit の install hook の時点で pnpm が入っているときだけ設定される。sandbox の作成後に pnpm を入れた場合は、`pnpm config set --global store-dir <workspace>/<先頭の dir>/node_modules/.pnpm-store` を手で実行する
- `dirs` の 2 つ目以降のディレクトリでは、store とマウントが別になり、ハードリンクを張れない (パッケージはコピーされる)。pnpm のモノレポでは、ワークスペースのルートを先頭に置く
