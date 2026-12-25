# sbx-docs

sandbox 内から `sbx` と `Kit v3` のドキュメントを読めるようにする

## sandbox への変更

- `docs.docker.com` への GET / HEAD が許可される
- GitHub の `docker/sandbox-kit-spec` と `docker/sbx-releases` の読み取り (GET / HEAD) が許可される
  - `github.com`、`raw.githubusercontent.com`、`api.github.com` (`/repos/...`) が対象

## 使い方

```yaml
# sbxenv.yaml
kits:
  - source: "git+https://github.com/nonuplet/koko-sbx-kits.git#ref=main&dir=v3-mixins/common/sbx-docs"
```

## 注意点

- `git clone` は許可していない。仕様のファイルは `raw.githubusercontent.com` から取得する
