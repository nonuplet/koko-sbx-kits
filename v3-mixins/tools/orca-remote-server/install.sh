#!/usr/bin/env bash
# GitHub のリリースから Orca のサーバ単体版 (orca-server-linux-<arch>.tar.gz) を agent ユーザのディレクトリに入れる。
# orca-remote-server.yaml の install hook から、agent ユーザで、kit の args を引数にして呼ばれる。
# 更新するときも、orca-update (orca-update.sh) からこのスクリプトが呼ばれる (サーバ単体版には自己更新の仕組みが無い)。
#
# 使い方: install.sh [--version=<latest|X.Y.Z>]
#   --version: 入れるバージョン (既定: latest)
set -euo pipefail

version=latest
for arg in "$@"; do
	case "$arg" in
	--version=*) version="${arg#*=}" ;;
	*)
		echo "不明な引数: $arg" >&2
		exit 1
		;;
	esac
done

# 手で実行されたときにも、URL に入る値を確かめる (kit の args は pattern で確かめている)
if ! [[ "$version" =~ ^(latest|[0-9]+\.[0-9]+\.[0-9]+)$ ]]; then
	echo "バージョンは latest か X.Y.Z の形で指定する: $version" >&2
	exit 1
fi

case "$(uname -m)" in
x86_64) arch=x64 ;;
aarch64 | arm64) arch=arm64 ;;
*)
	echo "対応していないアーキテクチャ: $(uname -m)" >&2
	exit 1
	;;
esac

if [ "$version" = latest ]; then
	base=https://github.com/stablyai/orca/releases/latest/download
else
	base="https://github.com/stablyai/orca/releases/download/v$version"
fi
asset="orca-server-linux-$arch.tar.gz"
sums=orca-server-sha256sums.txt

# serve.sh と揃える。新しい版は .new に展開してから入れ替え、1 つ前の版を .old に残す
# (問題があれば、ディレクトリ名を戻すだけで元の版に戻せる)
prefix="$HOME/.local/share/orca-remote-server"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

echo "Orca サーバ ($version, linux-$arch) を入れる"
curl -fsSL -o "$tmp/$asset" "$base/$asset"
curl -fsSL -o "$tmp/$sums" "$base/$sums"

# sha256sum --ignore-missing は、対象のファイルが一覧に無くても通ることがあるので、行を取り出して確かめる。
# 一覧は「<sha256>  <ファイル名>」(バイナリモードなら名前の前に *) の形を想定している
line=$(awk -v f="$asset" '$2 == f || $2 == "*" f' "$tmp/$sums")
if [ -z "$line" ]; then
	echo "$sums に $asset の行が無い" >&2
	exit 1
fi
(cd "$tmp" && printf '%s\n' "$line" | sha256sum -c -)

mkdir -p "$(dirname "$prefix")"
rm -rf "$prefix.new"
mkdir -p "$prefix.new"
# アーカイブは最上位に 1 つディレクトリを持つ前提 (未確認)
tar -xzf "$tmp/$asset" -C "$prefix.new" --strip-components=1
if [ ! -x "$prefix.new/bin/orca-ide" ]; then
	echo "展開したアーカイブに bin/orca-ide が無い。中身:" >&2
	find "$prefix.new" -maxdepth 2 >&2
	exit 1
fi

rm -rf "$prefix.old"
if [ -d "$prefix" ]; then
	mv "$prefix" "$prefix.old"
fi
mv "$prefix.new" "$prefix"
"$prefix/bin/orca-ide" --version

# orca-ide pair などを手で実行できるよう、PATH に追加する。
# bin に同梱の node があると他の kit の node を隠してしまうので、末尾に足す。
# 更新で何度も実行されるので、既にあれば足さない。
# sandbox-persistent.sh は agent 所有なので、root でなくても追記できる
# shellcheck disable=SC2016
path_line='export PATH="$PATH:$HOME/.local/share/orca-remote-server/bin"'
if ! grep -qxF "$path_line" /etc/sandbox-persistent.sh 2>/dev/null; then
	printf '%s\n' "$path_line" >>/etc/sandbox-persistent.sh
fi
