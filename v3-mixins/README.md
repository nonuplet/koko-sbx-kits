# v3-mixins

Kit v3 のmixin集です。

## 一覧

使い方・引数・注意点は、各 mixin の README にあります。

### claude

| mixin                                                                   | 内容                                                               |
| ----------------------------------------------------------------------- | ------------------------------------------------------------------ |
| [`claude-block-bypass`](claude/claude-block-bypass/README.md)           | Claude Code の bypass モードを管理設定で禁止する                   |
| [`plugin-gopls-lsp`](claude/plugin-gopls-lsp/README.md)                 | Claude Code に Go の LSP プラグイン (gopls-lsp) を入れる           |
| [`plugin-rust-analyzer-lsp`](claude/plugin-rust-analyzer-lsp/README.md) | Claude Code に Rust の LSP プラグイン (rust-analyzer-lsp) を入れる |

### common

| mixin                                                 | 内容                                                                 |
| ----------------------------------------------------- | -------------------------------------------------------------------- |
| [`build-essential`](common/build-essential/README.md) | C / C++ のコンパイラとリンカ (build-essential) を入れる              |
| [`common`](common/common/README.md)                   | どのプロジェクトでも使う共通の設定 (ホストの Git の author) を入れる |
| [`sbx-docs`](common/sbx-docs/README.md)               | `sbx` と Kit v3 のドキュメントを読めるようにする                     |

### github

| mixin                                                           | 内容                                                                     |
| --------------------------------------------------------------- | ------------------------------------------------------------------------ |
| [`github-docs`](github/github-docs/README.md)                   | GitHub に関連するドキュメントを読めるようにする                          |
| [`github-graphql`](github/github-graphql/README.md)             | GitHub の GraphQL API を許可し、`gh pr create` などを使えるようにする    |
| [`github-repo`](github/github-repo/README.md)                   | 指定したリポジトリへの git fetch / push と REST API の読み取りを許可する |
| [`github-repo-readonly`](github/github-repo-readonly/README.md) | 指定したリポジトリの読み取りだけを許可する                               |

### go

| mixin                                   | 内容                                                                       |
| --------------------------------------- | -------------------------------------------------------------------------- |
| [`go-dist`](go/go-dist/README.md)       | sandbox の作成中だけ、Go の配布元への接続を許可する                        |
| [`go-docs`](go/go-docs/README.md)       | Go とパッケージのドキュメントを読めるようにする                            |
| [`go-install`](go/go-install/README.md) | go.dev から Go を入れる                                                    |
| [`go-proxy`](go/go-proxy/README.md)     | Go のモジュールのプロキシへの接続を許可し、`go get` などを使えるようにする |
| [`go-setup`](go/go-setup/README.md)     | `go.mod` / `go.work` の依存モジュールを取得する                            |
| [`go-vulndb`](go/go-vulndb/README.md)   | `govulncheck` が使う脆弱性データベースへの接続を許可する                   |
| [`gopls`](go/gopls/README.md)           | Go の LSP (gopls) の最新版を入れる                                         |

### mise

| mixin                         | 内容                                                                |
| ----------------------------- | ------------------------------------------------------------------- |
| [`mise`](mise/mise/README.md) | mise を入れ、`mise.toml` などにあるツールチェインをインストールする |

### node

| mixin                                                       | 内容                                                                                   |
| ----------------------------------------------------------- | -------------------------------------------------------------------------------------- |
| [`node-dist`](node/node-dist/README.md)                     | proto や mise などが nodejs.org から Node.js を入れて動かせるようにする                |
| [`node-install`](node/node-install/README.md)               | nodejs.org から Node.js を、続けてパッケージマネージャを入れる                         |
| [`node-modules-bind`](node/node-modules-bind/README.md)     | `node_modules` に、ホストと共有しない sandbox の中のディレクトリをバインドマウントする |
| [`node-modules-volume`](node/node-modules-volume/README.md) | `node_modules` を、ホストと共有しない volume に置く                                    |
| [`node-setup`](node/node-setup/README.md)                   | `package.json` の依存パッケージをインストールする                                      |
| [`npm-registry`](node/npm-registry/README.md)               | npm のレジストリへの接続を許可し、`npm install` などを使えるようにする                 |

### proto

| mixin                            | 内容                                                               |
| -------------------------------- | ------------------------------------------------------------------ |
| [`proto`](proto/proto/README.md) | proto を入れ、`.prototools` にあるツールチェインをインストールする |

### rust

| mixin                                                               | 内容                                                              |
| ------------------------------------------------------------------- | ----------------------------------------------------------------- |
| [`cargo-registry`](rust/cargo-registry/README.md)                   | crates.io への読み取りの接続を許可する                            |
| [`rust-setup`](rust/rust-setup/README.md)                           | Rust のツールチェインを入れ、`Cargo.toml` の依存 crate を取得する |
| [`rust-toolchain-registry`](rust/rust-toolchain-registry/README.md) | Rust のツールチェインの配布元への接続を許可する                   |
| [`rustup-install`](rust/rustup-install/README.md)                   | rustup を入れる                                                   |

### tools

| mixin                                                      | 内容                                                                        |
| ---------------------------------------------------------- | --------------------------------------------------------------------------- |
| [`dprint-setup`](tools/dprint-setup/README.md)             | dprint のプラグインを作成時に入れ、外へ接続せずに dprint を使えるようにする |
| [`orca-remote-server`](tools/orca-remote-server/README.md) | Orca のサーバを動かし、ホストの Orca から接続できるようにする               |
| [`rex-server`](tools/rex-server/README.md)                 | Rex のサーバを常駐させ、ホストの Rex から SSH で接続できるようにする        |
