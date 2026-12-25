# node-install

nodejs.org から Node.js を入れ、引数か package.json の packageManager で指定されたパッケージマネージャを入れる

## sandbox への変更

- Node.js が nodejs.org の Linux 版で `~/.local/share/node-install` (agent ユーザ) に入り、その `bin` が PATH の先頭に追加される
  - npm のグローバルのインストール先もここになるので、`npm install -g` を sudo なしで使える
- `packageManager` 引数か `package.json` の `packageManager` (`pnpm@9.15.0` など) で指定されたパッケージマネージャが `npm install -g` で入る
- インストール用のスクリプトが `/usr/local/lib/sbx-kits/node-install/install.sh` に置かれる
- install hook の実行中だけ、`registry.npmjs.org` への接続が許可される (`nodejs.org` は `node/node-dist` が許可する)

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/node/node-install"
    args:
      version: "22" # 省略すると .node-version / .nvmrc、無ければ最新の LTS
      packageManager: pnpm@9 # 省略すると package.json の packageManager
```

## 引数

| 名前             | 必須 | 既定値 | 説明                                                                                                                                                                       |
| ---------------- | ---- | ------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `version`        |      | `auto` | `auto` / `lts` / `latest` / `22` / `22.11` / `22.11.0`。`auto` は `.node-version`、`.nvmrc` の順に読み、どちらも無ければ最新の LTS                                         |
| `dir`            |      | `.`    | `package.json` のあるディレクトリ (ワークスペースからの相対パス)。`node/node-setup` の `dir` と揃える                                                                      |
| `packageManager` |      | `auto` | `auto` / `none` / `pnpm@9.15.0` / `pnpm@9` / `pnpm` (npm / pnpm / yarn / bun)。`auto` は `package.json` の `packageManager` に従う。指定すると `package.json` より優先する |

## 依存

- `node-dist`: `node/node-dist` も kits に入れる (node の実行に要る `libatomic1` と、`nodejs.org` への接続の許可)
- `node-install` を provides する。`node/node-setup`、`node/node-modules-volume`、`node/node-modules-bind` は `integrates: ["node-install"]` で、この kit の後に実行される

## 注意点

### 一緒に使う kit

- `.prototools` や `mise.toml` で node を入れる `proto/proto` / `mise/mise` と一緒に使わない。どちらの node が使われるかが PATH の順で決まり、分かりにくくなる
- `node/node-setup` の `packageManager` 引数で pnpm などを指定するときは、この kit の `packageManager` 引数も指定する
- runtime では `nodejs.org` もレジストリも許可していない。sandbox の中でパッケージを追加するときは、`node/npm-registry` も kits に入れる

### Node.js のバージョン

- `.node-version` / `.nvmrc` は `dir` からワークスペースのルートまでさかのぼって探す。`.nvmrc` の `lts/*`、`lts/<codename>`、`node` も使える
- ダウンロードした Node.js は `SHASUMS256.txt` の sha256 で検証する。`SHASUMS256.txt` の GPG 署名は検証しない

### パッケージマネージャ

入るものは、`packageManager` 引数の値で次のように決まる。

1. `none`: 何も入れない
2. バージョン付き (`pnpm@9` など): 引数のもの。`package.json` は見ない
3. バージョンなし (`pnpm` など): 引数のパッケージマネージャを入れ、バージョンは次のように決まる
   - `package.json` の `packageManager` が同じパッケージマネージャなら、そのバージョン
   - そうでなければ、そのパッケージマネージャの最新版 (npm のレジストリの latest)。ただし `npm` は Node.js に同梱のものを使い、`yarn` は sandbox の作成が失敗する
4. `auto` (既定): `package.json` の `packageManager` のもの。無ければ何も入れない

例:

| `packageManager` 引数 | `package.json` の `packageManager` | 入るもの                   |
| --------------------- | ---------------------------------- | -------------------------- |
| `none`                | `pnpm@9.15.0`                      | 何も入らない               |
| `pnpm@9`              | `pnpm@8.15.0`                      | pnpm 9 系の最新版          |
| `pnpm`                | `pnpm@9.15.0`                      | pnpm 9.15.0                |
| `pnpm`                | 無い / `yarn@4.5.0`                | pnpm の最新版              |
| `npm`                 | 無い                               | Node.js に同梱の npm       |
| `yarn`                | 無い                               | (sandbox の作成が失敗する) |
| `auto`                | `pnpm@9.15.0`                      | pnpm 9.15.0                |
| `auto`                | 無い                               | 何も入らない               |

- **lockfile (**`pnpm-lock.yaml`**、**`yarn.lock` **など) からは判断しない**。
  - lockfile から推測するとバージョンが分からず最新版を入れることになり、lockfile の形式と合わなくなることがあるため
  - lockfile しか無いと npm 以外は入らず、`node/node-setup` が pnpm などを見つけられずに失敗する
- `yarn` は、1 と 2 以降で lockfile の形式などが違うので、バージョンが決まらないときは入れずに失敗する。`yarn@1` や `yarn@4` のように指定する。2 以降は `@yarnpkg/cli-dist` を入れる
- URL などバージョン以外の指定だと、sandbox の作成が失敗する

### インストールのタイミング

- インストールは sandbox の作成時にだけ動く。`.node-version` や `packageManager` を変えても、既存の sandbox には反映されない
