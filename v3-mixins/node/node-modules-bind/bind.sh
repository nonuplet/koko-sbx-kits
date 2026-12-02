#!/usr/bin/env bash
# ワークスペースの node_modules に、sandbox の中のディレクトリをバインドマウントする。
# node-modules-bind.yaml の install hook と startup hook から、root で、kit の args を引数にして呼ばれる。
# バインドマウントは stop で外れるので、起動のたびに startup hook で付け直す。
# 作成時に install hook と startup hook のどちらが先に動くかは仕様で決まっていないので、両方から呼ぶ。
# 2 回目は付いていれば何もしない
#
# 使い方: bind.sh --dirs=<dir>[,<dir>...]
#   --dirs: node_modules を置くディレクトリ (ワークスペースからの相対パス) のカンマ区切り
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
	echo "ワークスペースが無いので、node_modules のバインドを飛ばす"
	exit 0
fi

# mountpoint が無いと下の if が偽になるだけで先に進んでしまうので、先に確かめる
for cmd in mount mountpoint; do
	if ! command -v "$cmd" >/dev/null; then
		echo "$cmd が無いので、バインドできない" >&2
		exit 1
	fi
done

# バインド元は writable layer に置く。stop / start では残り、sandbox の削除で消える
store_root=/var/lib/sbx-kits/node-modules-bind

IFS=, read -r -a dir_list <<<"$dirs"
for dir in "${dir_list[@]}"; do
	base="$WORKSPACE_DIR/$dir"
	target="$base/node_modules"
	source="$store_root/$dir/node_modules"

	if [ ! -d "$base" ]; then
		echo "$base が無いので、バインドを飛ばす" >&2
		continue
	fi
	if mountpoint -q "$target"; then
		continue
	fi
	# シンボリックリンクだとリンク先 (ワークスペースの外のこともある) にマウントしてしまうので止める
	if [ -L "$target" ]; then
		echo "$target がシンボリックリンクなので、バインドできない" >&2
		exit 1
	fi

	mkdir -p "$source" "$target"
	chown 1000:1000 "$source"
	mount --bind "$source" "$target"
	echo "$target に $source をバインドした"
done
