#!/usr/bin/env bash
# pnpm の store を、バインドした node_modules の中に置くよう設定する。
# node-modules-bind.yaml の install hook から、agent ユーザで、kit の args を引数にして呼ばれる。
#
# 使い方: pnpm-store.sh --dirs=<dir>[,<dir>...]
#   --dirs: node_modules を置くディレクトリ (ワークスペースからの相対パス) のカンマ区切り。store は先頭のディレクトリに置く

# hook は sandbox-persistent.sh を読まず、pnpm を入れた kit が通した PATH が見えないので、最初に読み込む。
# set -u より前に読むのは、このファイルが未定義の変数を参照していても止まらないようにするため
if [ -f /etc/sandbox-persistent.sh ]; then
	# shellcheck source=/dev/null
	. /etc/sandbox-persistent.sh
fi
set -eu

dirs=.
for arg in "$@"; do
	case "$arg" in
	--dirs=*) dirs="${arg#*=}" ;;
	*)
		echo "不明な引数: $arg" >&2
		exit 1
		;;
	esac
done

if [ -z "${WORKSPACE_DIR:-}" ]; then
	echo "ワークスペースが無いので、store の設定を飛ばす"
	exit 0
fi
if ! command -v pnpm >/dev/null; then
	echo "pnpm が無いので、store の設定を飛ばす"
	exit 0
fi

dir="${dirs%%,*}"
if [ ! -d "$WORKSPACE_DIR/$dir" ]; then
	echo "$WORKSPACE_DIR/$dir が無いので、store の設定を飛ばす" >&2
	exit 0
fi

# store は node_modules と同じマウントの中にないとハードリンクを張れない。
# 同じファイルシステムでも、マウントポイントをまたぐと link(2) は EXDEV で失敗するので、
# writable layer の既定の store ではなく、バインドした node_modules の中に置く。
# proto などの shim はカレントディレクトリから pnpm のバージョンを決めるので、
# node-setup が pnpm install を実行するのと同じディレクトリで実行する
cd "$WORKSPACE_DIR/$dir"
pnpm config set --global store-dir "$WORKSPACE_DIR/$dir/node_modules/.pnpm-store"
