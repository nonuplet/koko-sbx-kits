# claude-block-bypass

Claude Code の bypass モードを管理設定で禁止する。
`sbx/claude` など、 `--dangerously-skip-permissions` がデフォルトで付いてしまう workload で使う。

## sandbox への変更

- `/etc/claude-code/managed-settings.d/90-claude-block-bypass.json` (root 所有) に `permissions.disableBypassPermissionsMode: "disable"` が置かれる
  - `--dangerously-skip-permissions` が無視され、bypass モードに切り替えられなくなる
  - 起動時のモードは、設定の `defaultMode` (無ければ Claude Code の既定) になる

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/claude/claude-block-bypass"
```

## 注意点

- `sbx/shell` + `sbx/claude-mixin` では不要。
- sandbox の `agent` ユーザは passwordless sudo を持つため、root 所有にしても sandbox 内から設定を消すことはできる。agent が自分で外さないようにするための設定であり、境界ではない
