#!/usr/bin/env bash
# ワークスペースの go.mod / go.work の依存モジュールを取得する。
# go-setup.yaml の install hook から、agent ユーザで、kit の args を引数にして呼ばれる。
#
# 使い方: install.sh [--dir=<dir>]
#   --dir: go.mod のあるディレクトリ (ワークスペースからの相対パス、既定: .)
# ワークスペースは環境変数 WORKSPACE_DIR で受け取る

# hook は sandbox-persistent.sh を読まず、Go を入れた kit が通した PATH が見えないので、最初に読み込む。
# Go を入れる kit は、PATH を sandbox-persistent.sh に追記する前提 (go-install など)。
# set -u より前に読むのは、このファイルが未定義の変数を参照していても止まらないようにするため
if [ -f /etc/sandbox-persistent.sh ]; then
	# shellcheck source=/dev/null
	. /etc/sandbox-persistent.sh
fi
set -eu

dir=.
for arg in "$@"; do
	case "$arg" in
	--dir=*) dir="${arg#*=}" ;;
	*)
		echo "不明な引数: $arg" >&2
		exit 1
		;;
	esac
done

if [ -z "${WORKSPACE_DIR:-}" ]; then
	echo "ワークスペースが無いので、依存モジュールの取得を飛ばす"
	exit 0
fi
# 既定値の . は必ずあるので、無いのは dir を明示したときだけ。設定のミスとして止める
if [ ! -d "$WORKSPACE_DIR/$dir" ]; then
	echo "dir 引数のディレクトリ ($dir) がワークスペースに無い" >&2
	exit 1
fi
cd "$WORKSPACE_DIR/$dir"
# go は go.mod / go.work を親へさかのぼって探すので、dir に無いときに無関係な親のモジュールを取得しないよう、ここで確かめる
if [ ! -f go.mod ] && [ ! -f go.work ]; then
	echo "go.mod / go.work が無いので、依存モジュールの取得を飛ばす"
	exit 0
fi
if ! command -v go >/dev/null; then
	echo "go が見つからない。go/go-install や proto, mise などで入れる" >&2
	exit 1
fi

# go.mod / go.work の toolchain / go の行が入っている Go より新しいと、ここで GOTOOLCHAIN=auto により
# その Go がモジュールのプロキシから取得され、以降のコマンドもその Go で動く
go version

# vendor があると、ビルドは vendor のモジュールを使うので取得しない。
# go.work があるときの vendor は、go work vendor で go.work の隣に作られる
if [ -f vendor/modules.txt ]; then
	echo "vendor/modules.txt があるので、依存モジュールの取得を飛ばす"
	exit 0
fi

# go mod download は go.mod / go.sum を書き換えない
echo "go mod download"
go mod download
