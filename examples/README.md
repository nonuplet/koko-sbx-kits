# examples

`sbxenv.yaml` の作例集です。

## 使い方

1. ホストの `kit.allowedSources` に、このリポジトリを追加しておく（[README.md](../README.md) の「他のプロジェクトから使う」を参照）
2. 使いたいファイルを、自分のプロジェクトの直下に `sbxenv.yaml` という名前でコピーする
3. プロジェクトに合わせて、`name` (sandbox の名前)、kits、`sandboxOptions` を直す
4. プロジェクトの直下で `sbx env run` を実行する

`workspace: .` は、`sbxenv.yaml` を置いたディレクトリをマウントします。`examples/` の中のまま実行すると、`examples/` がワークスペースになります。

## sbxenv ファイル

| ファイル               | 内容                                                                     |
| ---------------------- | ------------------------------------------------------------------------ |
| `go.yaml`              | go-install で Go を入れる、Go のプロジェクト                             |
| `node.yaml`            | node-install で node とパッケージマネージャを入れる、node のプロジェクト |
| `orca.yaml`            | Orca のサーバを動かし、ホストの Orca から接続する (ポートの公開の例)     |
| `proto-node-pnpm.yaml` | ツールチェインの管理に proto を使う、node + pnpm のプロジェクト          |
| `rust.yaml`            | Rustプロジェクトの基本構成                                               |
