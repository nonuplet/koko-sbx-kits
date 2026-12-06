#!/usr/bin/env bash
# 指定された Go のツールを go install で入れ、入れた先を PATH に追加する。
# go-tools.yaml の install hook から、agent ユーザで、kit の args を引数にして呼ばれる。
#
# 使い方: install.sh --packages=<pkg[@version]>[,<pkg[@version]>...]
#   --packages: go install するパッケージ。@version が無ければ @latest

# hook は sandbox-persistent.sh を読まず、Go を入れた kit が通した PATH が見えないので、最初に読み込む。
# set -u より前に読むのは、このファイルが未定義の変数を参照していても止まらないようにするため
if [ -f /etc/sandbox-persistent.sh ]; then
	# shellcheck source=/dev/null
	. /etc/sandbox-persistent.sh
fi
set -eu

packages=
for arg in "$@"; do
	case "$arg" in
	--packages=*) packages="${arg#*=}" ;;
	*)
		echo "不明な引数: $arg" >&2
		exit 1
		;;
	esac
done

if [ -z "$packages" ]; then
	echo "packages が空なので、ツールのインストールを飛ばす"
	exit 0
fi
if ! command -v go >/dev/null; then
	echo "go が見つからない。go/go-install や proto, mise などで入れる" >&2
	exit 1
fi

# ワークスペースの go.mod (toolchain の行など) の影響を受けないよう、ホームで実行する。
# go install <pkg>@<version> はカレントのモジュールを使わず、ツールのモジュールの go.mod だけに従う
cd "$HOME"

IFS=, read -r -a pkgs <<<"$packages"
for pkg in "${pkgs[@]}"; do
	if [ -z "$pkg" ]; then
		continue
	fi
	# モジュールの外の go install はバージョンが必須なので、無ければ最新にする
	case "$pkg" in
	*@*) ;;
	*) pkg="$pkg@latest" ;;
	esac
	echo "go install $pkg"
	go install "$pkg"
done

# go install の入れ先 (GOBIN、無ければ GOPATH の最初の要素の bin) が PATH に無ければ追加する。
# go-install は ~/go/bin を通しているが、mise / proto などで入れた Go では通っていないことがあるため
bin=$(go env GOBIN)
if [ -z "$bin" ]; then
	gopath=$(go env GOPATH)
	bin="${gopath%%:*}/bin"
fi
case ":$PATH:" in
*":$bin:"*) ;;
*)
	echo "$bin を PATH に追加する"
	# sandbox-persistent.sh は agent 所有なので、root でなくても追記できる
	# shellcheck disable=SC2016
	printf 'export PATH=%q:"$PATH"\n' "$bin" >>/etc/sandbox-persistent.sh
	;;
esac
