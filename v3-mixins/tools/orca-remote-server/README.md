# orca-remote-server

sandbox の中で Orca のheadlessサーバ (orca-ide serve) を動かし、ホストの Orca から Remote Orca Server として接続できるようにする

> [!NOTE]
> WSL の sbx と Windows の Orca の組み合わせでだけ動作を確認している。
> macos や Linux などでは、素直に `sbx ssh` を使った方がよい。

## sandbox への変更

- Orca のサーバ単体版 (`orca-server-linux-<arch>.tar.gz`) が GitHub のリリースから `~/.local/share/orca-remote-server` (agent ユーザ) に入り、その `bin` が PATH の末尾に追加される
- sandbox の起動のたびに `orca-ide serve` が `0.0.0.0:<port>` で起動する。出力 (ペアリング URL を含む) は `~/.local/state/orca-remote-server/serve.log` に追記される
- Orca から開くターミナルは、agent ユーザのログインシェル (bash) で開く
- sandbox は最後のセッションが切れても止まらなくなる (`long-running@1`。`sbx run -d` と同じ)
- 更新用の `orca-update` とペアリング用の `orca-pair` が `/usr/local/bin` に、インストール用のスクリプトが `/usr/local/lib/sbx-kits/orca-remote-server/` に置かれる
- Orca のリリースのダウンロードが許可される (作成時と runtime の両方)
  - `github.com` は `/stablyai/orca/releases/(latest/)download/**` への GET / HEAD だけ
  - `release-assets.githubusercontent.com` / `objects.githubusercontent.com` (アセットのリダイレクト先) は GET / HEAD だけ

## 使い方

ホスト側のポートは sbxenv の `ports` で固定する。`hostIP` を省略すると、ホストのループバックだけで待ち受ける。

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/tools/orca-remote-server"
ports:
  - sandbox: 16768
    host: 16768
```

sandbox を作成したら、ペアリング URL を発行する。URL だけが出力される。

```bash
sandbox=orca # sandbox の名前
sbx exec "$sandbox" orca-pair
```

ホストの Orca の Settings → Remote Orca Servers → Add server にペアリング URL を貼り付け、SSH トンネルのチェックを入れて追加する。接続先が `127.0.0.1` のペアリング URL は、チェックを入れないと登録できない。sbx のポートの公開がトンネルの役割をするので、SSH トンネルでなくてもチェックを入れてよい。

プロジェクトは Add project でこのサーバを選び、sandbox の中のパス (ワークスペースはホストと同じパス) を指定する。

ペアリングコードは使い捨てなので、Orca を登録し直すときも `orca-pair` で発行し直す。

### sandbox を複数動かす

`port` (sandbox の中のポート) はそのままにして、ホスト側のポートだけを sandbox ごとに変える。ペアリング URL にはホスト側のポートを書くので、`pairingAddress` にも同じポートを指定する。

```yaml
# sbxenv.yaml (2 つ目の sandbox)
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/tools/orca-remote-server"
    args:
      pairingAddress: "127.0.0.1:16769"
ports:
  - sandbox: 16768
    host: 16769
```

### 更新する

ホストの Orca が更新されたら、サーバも更新する。`orca-update` はサーバを止めてから入れ替えるので、更新したら sandbox を再起動する。

```bash
# sandbox の中で実行する。orca-update 1.4.280 のように版も指定できる。-y で確認を飛ばす
orca-update
```

```bash
# ホストで実行する
sandbox=orca # sandbox の名前
sbx stop "$sandbox" && sbx run -d --name "$sandbox"
```

1 つ前の版は `~/.local/share/orca-remote-server.old` に残る。戻すときはディレクトリ名を入れ替えて再起動する。

## 引数

| 名前             | 必須 | 既定値      | 説明                                                                                                                                                    |
| ---------------- | ---- | ----------- | ------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `version`        |      | `latest`    | 作成時に入れるバージョン。`latest` か `1.4.280` の形                                                                                                    |
| `port`           |      | `16768`     | sandbox の中で待ち受けるポート。sbxenv の `ports` の `sandbox` と揃える                                                                                 |
| `pairingAddress` |      | `127.0.0.1` | ペアリング URL に書き込む接続先。ポートを省略すると `port` が補われるので、ホスト側のポートが `port` と違うときは `127.0.0.1:<ホスト側のポート>` にする |

## 注意点

### Orca のセットアップ・更新

- **ホスト側のポートを Orca 既定の 6768 にしない**。ホストのデスクトップ版の Orca が 6768 で待ち受けているため、ポートが被る
- `pairingAddress` を変え忘れたときは、`orca-pair 127.0.0.1:<ホスト側のポート>` で接続先を指定して発行し直せる
- Orca サーバは互換性のある版でないと接続できず、古いと機能が欠けることがある。ホストの Orca の更新に合わせてサーバも更新する
- `orca-update` はサーバを止めるので、サーバの上で動いているターミナルやエージェントも、sandbox を再起動するまで使えなくなる。作業していないときに実行する
- `orca-update` は Orca のターミナルからは実行できない (サーバを止めると、そのターミナルも閉じるため)。`sbx exec -it <sandbox> bash` などで入って実行する

### 使用時の注意

- 今のところ、**ホスト側の設定を、リモートに自動反映する仕組みはない**
  - `orca-ide` に設定の import/export コマンドがなく、ブランチ名のprefixなど、手動で設定する必要がある。作業ごとにsandboxを作って運用するのは不向き。
- エージェントの CLI と認証は sandbox の中のものが使われる (`sbx/claude-mixin` など)。ホストの Orca のログインは引き継がれない
- サーバの起動は startup hook で行うので、sandbox の起動直後はまだ待ち受けていないことがある

### sbx

- `long-running@1` は `sbx kit add` では付けられない。sandbox の作成時に入れる
- ホスト側のポートは kit では固定できない。sbxenv の `ports` で固定する。
  - 一時的な設定であれば、 `sbx port publish` で固定してもよい (固定しないと起動のたびに変わり、再ペアリングが要る)
