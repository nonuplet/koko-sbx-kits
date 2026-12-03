#!/usr/bin/env bash
# node_modules の volume を空にして、agent ユーザの所有にする。
# node-modules-volume.yaml の install hook から、root で、kit の args を引数にして呼ばれる。
#
# 使い方: clean.sh --project-dir=<path> --dir=<dir>
#   --project-dir: ワークスペースの絶対パス
#   --dir:         node_modules を置くディレクトリ (project-dir からの相対パス)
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

node_modules="$project_dir/$dir/node_modules"
# volume は sandbox を削除しても残り、同じ名前で作り直すと付け直されるが、
# 前の sandbox の途中の状態 (中身が空のファイルなど) が残っていることがあるので、作成時に空にする。
# あわせて、ext4 のルートにある root 所有の lost+found も消える
# (残すと pnpm がパッケージとして読み、Permission denied で install が失敗する)
find "$node_modules" -mindepth 1 -delete
chown 1000:1000 "$node_modules"
