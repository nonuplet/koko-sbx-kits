# rust-setup

プロジェクトのツールチェインのファイルに従って Rust を入れ、`Cargo.toml` の依存 crate を取得する

## sandbox への変更

- sandbox の作成時に、ツールチェインが `~/.rustup` (agent ユーザ) に入る
  - `<workspace>/<dir>` からワークスペースのルートまでさかのぼって、最初に見つかった `rust-toolchain.toml` / `rust-toolchain` の内容 (channel / components / targets / profile) で入る
  - 見つからなければ `stable` が `minimal` プロファイル (`rustc` / `cargo` / `rust-std` だけ) で入り、既定のツールチェインになる
- `<workspace>/<dir>/Cargo.toml` があれば、sandbox の作成時に `cargo fetch` で依存 crate が `~/.cargo` に取得される
  - Cargo のワークスペースのルートに `Cargo.lock` があるときは、`--locked` で書き換えずに取得する
- インストール用のスクリプトが `/usr/local/lib/sbx-kits/rust-setup/install.sh` に置かれる
- install hook の実行中だけ、`static.rust-lang.org`、`index.crates.io`、`static.crates.io` への接続が許可される

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/rust/rust-setup"
```

## 引数

| 名前  | 必須 | 既定値 | 説明                                                           |
| ----- | ---- | ------ | -------------------------------------------------------------- |
| `dir` |      | `.`    | `Cargo.toml` のあるディレクトリ (ワークスペースからの相対パス) |

## 依存

- `rustup-install`: `rust/rustup-install` も kits に入れる

## 注意点

- ツールチェインのファイルがあるときは、既定のツールチェインを設定しない。`dir` の外 (ツールチェインのファイルが効かないディレクトリ) では、cargo / rustc が `no default toolchain` で失敗する
- 扱えるのは 1 つの `dir` だけ。モノレポで、ツールチェインや Cargo のワークスペースが別のディレクトリが複数あるときは、1 つを選ぶ
- `cargo fetch` は取得だけで、ビルドはしない (`build.rs` も動かない)
- 取得するのは crates.io の crate だけ。git の依存や、別のレジストリの crate があると、取得元が許可されていないので `cargo fetch` が失敗し、sandbox の作成も失敗する
- インストールは sandbox の作成時にだけ動く。ツールチェインのファイルや `Cargo.lock` を変えても、既存の sandbox には反映されない。sandbox の中で取得できるようにするには、取得元への接続を許可する `rust/rust-toolchain-registry` / `rust/cargo-registry` を kits に入れる
- `dir` のディレクトリがワークスペースに無いと、sandbox の作成が失敗する (`Cargo.toml` が無いだけなら、取得を飛ばす)
