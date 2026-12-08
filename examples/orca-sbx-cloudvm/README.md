# orca-sbx-cloudvm

Orca の Cloud VM (environment recipe) の機能で、作業ごとに sbx の sandbox を作り、Remote Orca Server として接続する example です。
動作確認用の最小構成で、このリポジトリ自体を対象にしています。

以下のような環境を想定しています:

- 作業ごとに個別の sbx sandbox を使う (worktree を切らず、clone モードの sandbox を作る)
- sbx sandbox との通信には Remote Orca Server を使う (SSH トンネルではない)
- recipe のスクリプトは WSL (Linux) の bash で動く。ホストに `sbx` と `jq` が要る

## ファイル

| ファイル                   | 内容                                                                                   |
| -------------------------- | -------------------------------------------------------------------------------------- |
| `sbx-create.sh`            | sandbox を作り、ペアリング URL を発行して、recipe の結果の JSON を出力する             |
| `sbx-destroy.sh`           | sandbox を消す                                                                         |
| `common.sh`                | 上の 2 つから読み込む。sandbox の名前の決め方など                                      |
| `orca-cloudvm.sbxenv.yaml` | sandbox の sbxenv。Orca のサーバは `orca-remote-server` kit の startup hook で起動する |

## 使い方

リポジトリの直下の `orca.yaml` に recipe を書く。パスはリポジトリの直下から。

```yaml
environmentRecipes:
  - id: koko-sbx-kits
    name: koko-sbx-kits
    create: ./examples/orca-sbx-cloudvm/sbx-create.sh
    destroy: ./examples/orca-sbx-cloudvm/sbx-destroy.sh
```

Orca から recipe で workspace を作ると、`orca-<リポジトリ名>-<ID の先頭 8 文字>` の sandbox ができる。

Orca を通さずに試すときは、Orca が渡す変数を自分で入れて実行する。

```bash
ORCA_VM_INSTANCE_ID=orca-$(uuidgen) ORCA_REPO_PATH=$PWD ./examples/orca-sbx-cloudvm/sbx-create.sh
```

## 注意点

- ホスト側のポートは sbx が空いているものを選び、sandbox の起動のたびに変わる。sandbox を再起動したら、ペアリングし直しになる (suspend / resume はまだ無い)
- 初回の作成は kit のインストールで時間がかかる。recipe の `timeoutSeconds` を付けるなら、長めにする
- create が失敗すると、スクリプトがその sandbox を消す。Orca のタイムアウトで止められたときは消えないので、destroy で消す
