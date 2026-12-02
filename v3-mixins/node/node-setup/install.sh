#!/usr/bin/env bash
# ワークスペースの package.json の依存パッケージを、プロジェクトのパッケージマネージャでインストールする。
# node-setup.yaml の install hook から、kit の args を引数にして呼ばれる。
#
# 使い方: install.sh [--package-manager=<pm>] [--dir=<dir>] [--ignore-scripts=<bool>]
#   --package-manager: auto | npm | pnpm | yarn | bun (既定: auto)
#   --dir:             package.json のあるディレクトリ (ワークスペースからの相対パス、既定: .)
#   --ignore-scripts:  true | false (既定: false)

# hook は sandbox-persistent.sh を読まず、node を入れた kit が通した PATH が見えないので、最初に読み込む。
# node を入れる kit は、PATH を sandbox-persistent.sh に追記する前提 (proto など)。
# set -u より前に読むのは、このファイルが未定義の変数を参照していても止まらないようにするため
if [ -f /etc/sandbox-persistent.sh ]; then
	# shellcheck source=/dev/null
	. /etc/sandbox-persistent.sh
fi
set -eu

pm=auto
dir=.
ignore_scripts=false
for arg in "$@"; do
	case "$arg" in
	--package-manager=*) pm="${arg#*=}" ;;
	--dir=*) dir="${arg#*=}" ;;
	--ignore-scripts=*) ignore_scripts="${arg#*=}" ;;
	*)
		echo "不明な引数: $arg" >&2
		exit 1
		;;
	esac
done

if [ -z "${WORKSPACE_DIR:-}" ]; then
	echo "ワークスペースが無いので、依存パッケージのインストールを飛ばす"
	exit 0
fi
# 既定値の . は必ずあるので、無いのは dir を明示したときだけ。設定のミスとして止める
if [ ! -d "$WORKSPACE_DIR/$dir" ]; then
	echo "dir 引数のディレクトリ ($dir) がワークスペースに無い" >&2
	exit 1
fi
cd "$WORKSPACE_DIR/$dir"
if [ ! -f package.json ]; then
	echo "package.json が無いので、依存パッケージのインストールを飛ばす"
	exit 0
fi
if ! command -v node >/dev/null; then
	echo "node が見つからない。proto などで node を入れる kit を、この kit と一緒に kits に入れる" >&2
	exit 1
fi

if [ "$pm" = auto ]; then
	# "pnpm@9.0.0+sha512..." の形なので、@ より前を取る
	pm=$(node -p "String(require('./package.json').packageManager || '').split('@')[0]")
	if [ -z "$pm" ]; then
		if [ -f pnpm-lock.yaml ]; then
			pm=pnpm
		elif [ -f yarn.lock ]; then
			pm=yarn
		elif [ -f bun.lock ] || [ -f bun.lockb ]; then
			pm=bun
		else
			pm=npm
		fi
	fi
fi

# lockfile があるときは、lockfile を書き換えないコマンドでインストールする
case "$pm" in
npm)
	if [ -f package-lock.json ] || [ -f npm-shrinkwrap.json ]; then set -- ci; else set -- install; fi
	if [ "$ignore_scripts" = true ]; then set -- "$@" --ignore-scripts; fi
	;;
pnpm)
	set -- install
	if [ -f pnpm-lock.yaml ]; then set -- "$@" --frozen-lockfile; fi
	if [ "$ignore_scripts" = true ]; then set -- "$@" --ignore-scripts; fi
	;;
yarn)
	set -- install
	if ! command -v yarn >/dev/null; then
		echo "yarn が見つからない。.prototools などで yarn も入れる" >&2
		exit 1
	fi
	# yarn 1 (classic) と 2 以降 (berry) でオプションが違う
	case "$(yarn --version)" in
	1.*)
		if [ -f yarn.lock ]; then set -- "$@" --frozen-lockfile; fi
		if [ "$ignore_scripts" = true ]; then set -- "$@" --ignore-scripts; fi
		;;
	*)
		if [ -f yarn.lock ]; then set -- "$@" --immutable; fi
		if [ "$ignore_scripts" = true ]; then set -- "$@" --mode=skip-build; fi
		;;
	esac
	;;
bun)
	set -- install
	if [ -f bun.lock ] || [ -f bun.lockb ]; then set -- "$@" --frozen-lockfile; fi
	if [ "$ignore_scripts" = true ]; then set -- "$@" --ignore-scripts; fi
	;;
*)
	echo "package.json の packageManager ($pm) には対応していない" >&2
	exit 1
	;;
esac

if ! command -v "$pm" >/dev/null; then
	echo "$pm が見つからない。.prototools などで $pm も入れる" >&2
	exit 1
fi

echo "$pm $*"
"$pm" "$@"
