#!/usr/bin/env bash
# pnpm の store を、node_modules と同じ volume に置くよう設定する。
# node-modules-volume.yaml の install hook から、agent ユーザで、kit の args を引数にして呼ばれる。
#
# 使い方: pnpm-store.sh --project-dir=<path> --dir=<dir>
#   --project-dir: ワークスペースの絶対パス
#   --dir:         node_modules を置くディレクトリ (project-dir からの相対パス)

# hook は sandbox-persistent.sh を読まず、pnpm を入れた kit が通した PATH が見えないので、最初に読み込む。
# set -u より前に読むのは、このファイルが未定義の変数を参照していても止まらないようにするため
if [ -f /etc/sandbox-persistent.sh ]; then
	# shellcheck source=/dev/null
	. /etc/sandbox-persistent.sh
fi
set -eu

project_dir=
dir=.
for arg in "$@"; do
	case "$arg" in
	--project-dir=*) project_dir="${arg#*=}" ;;
	--dir=*) dir="${arg#*=}" ;;
	*)
		echo "不明な引数: $arg" >&2
		exit 1
		;;
	esac
done
if [ -z "$project_dir" ]; then
	echo "--project-dir が無い" >&2
	exit 1
fi

if ! command -v pnpm >/dev/null; then
	echo "pnpm が無いので、store の設定を飛ばす"
	exit 0
fi

# store は node_modules と同じファイルシステムにないとハードリンクを張れない。
# volume の外 (既定の store) にすると、pnpm がワークスペース直下に .pnpm-store を作る。
# proto などの shim はカレントディレクトリから pnpm のバージョンを決めるので、
# node-setup が pnpm install を実行するのと同じディレクトリで実行する
cd "$project_dir/$dir"
pnpm config set --global store-dir "$project_dir/$dir/node_modules/.pnpm-store"
