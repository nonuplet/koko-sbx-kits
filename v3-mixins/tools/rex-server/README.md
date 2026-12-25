# rex-server

sandbox の中で [Rex](https://www.superlogical.com/rex) のサーバを常駐させ、ホストの Rex から SSH (`<sandbox の名前>.sbx`) で接続できるようにする

## sandbox への変更

- `rex` (stable の最新版) と、付属の `rex-open` / `rex-net-*` が `/usr/local/bin` に入る
- Rex の端末タイプ `xterm-rex` の terminfo が `/usr/share/terminfo` に、SSH の設定が `/etc/ssh/ssh_config.d/50-rex.conf` に入る
- Claude Code があれば、`rex skill setup` で作った Rex の hook が `~/.claude/settings.json` に、skill が `/etc/claude-code/.claude/skills/rex` に入る
- sandbox の起動のたびに、agent ユーザで `rex server start` が実行される。ログは `rex server logs` で見られる
- sandbox は最後のセッションが切れても止まらなくなる (`long-running@1`。`sbx run -d` と同じ)
- install hook の実行中だけ、Rex の配布元への GET / HEAD が許可される
  - `pkgs.superlogical.com` は `/rex/install.sh` だけ
  - `blob.superlogical.com` は `/api/releases/rex/**` と `/download/rex/**` だけ
  - `dl.superlogical.com` (上の 2 つからのリダイレクト先) はすべてのパス

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: ${{ env.fileDir }}/../v3-mixins/tools/rex-server
```

ホストで `sbx setup ssh` を一度実行し、`<sandbox の名前>.sbx` に SSH で接続できるようにしておく。

```bash
sandbox=rex # sandbox の名前
sbx setup ssh
ssh "$sandbox.sbx" rex server status # 接続と、サーバが動いていることの確認
```

ホストの Rex では、`ssh://<sandbox の名前>.sbx` をリモートホストとして追加する (Mac 版では Add Remote Host…)。

## 依存

- `claude` (任意): `sbx/claude-mixin` を kits に入れると、その後に実行される

## 注意点

- `rex` のバージョンは固定できない。更新するときは sandbox を作り直す。ホストの Rex とバージョンを揃える必要はないが、離れすぎると接続を拒否される
- sandbox を止めると、サーバの上で動いているプログラムも終了する。セッションは次の起動で復元されるが、中身は新しいシェルになる
- `long-running@1` は `sbx kit add` では付けられない。sandbox の作成時に入れる
- クラウドの sandbox (`sbx --cloud`) は `long-running@1` に対応していないので、この kit を入れると作成できない

### エージェントの skill / hook (`rex skill setup`)

- Claude Code には、sandbox の作成時に Rex の skill と hook が自動で入る。`rex skill setup` を実行する必要はない
  - 既定では `~/.claude/skills` が読み取り専用でマウントされるので、skill は Claude Code の管理設定のディレクトリ (`/etc/claude-code/.claude/skills/rex`) に入れている。hook は通常どおり `~/.claude/settings.json` に入る
- Codex など、ほかのエージェントには自動で入らない。sandbox の中で `rex skill setup` を実行して入れる
- 既定では、エージェントの skill のディレクトリに sbx の共有 skill が読み取り専用でマウントされるので、`rex skill setup` は skill の書き込みに失敗する。sbxenv で `readwrite` にして sandbox を作ると書き込める

  ```yaml
  # sbxenv.yaml
  sandboxOptions:
    skills: readwrite
  ```

- `readwrite` にすると、Rex の skill は共有ストアに書かれ、この kit を入れていない sandbox からも見える。sandbox の中のエージェントが、ほかの sandbox で使う skill を書き換えられるようにもなる
