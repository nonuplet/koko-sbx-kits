#!/usr/bin/env bash
# go.dev の Linux 版の Go を agent ユーザのディレクトリに入れ、PATH に追加する。
# go-install.yaml の install hook から、agent ユーザで、kit の args を引数にして呼ばれる。
#
# 使い方: install.sh [--version=<auto|latest|X.Y|X.Y.Z|X.YrcN>] [--dir=<dir>]
#   --version: 入れる Go のバージョン (既定: auto)
#   --dir:     go.mod のあるディレクトリ (ワークスペースからの相対パス、既定: .)
# ワークスペースは環境変数 WORKSPACE_DIR で受け取る
set -euo pipefail

version=auto
dir=.
for arg in "$@"; do
	case "$arg" in
	--version=*) version="${arg#*=}" ;;
	--dir=*) dir="${arg#*=}" ;;
	*)
		echo "不明な引数: $arg" >&2
		exit 1
		;;
	esac
done

# バージョンの一覧とチェックサムは go.dev から、アーカイブは dl.google.com から取る。
# go.dev/dl/<file> も dl.google.com へのリダイレクトなので、直接取る
index_url='https://go.dev/dl/?mode=json&include=all'
dl=https://dl.google.com/go
# GOROOT はバイナリの場所から決まるので、GOROOT の設定は要らない
prefix="$HOME/.local/share/go-install"

workspace=
if [ -n "${WORKSPACE_DIR:-}" ]; then
	# 既定値の . は必ずあるので、無いのは dir を明示したときだけ。設定のミスとして止める
	if [ ! -d "$WORKSPACE_DIR/$dir" ]; then
		echo "dir 引数のディレクトリ ($dir) がワークスペースに無い" >&2
		exit 1
	fi
	workspace=$(cd "$WORKSPACE_DIR" && pwd)
fi

# $1 のファイルを、dir からワークスペースのルートまでさかのぼって探す。
# go コマンドも go.work / go.mod をカレントから親へさかのぼって探すが、ワークスペースの外までは見ない
find_up() {
	local d
	d=$(cd "$workspace/$dir" && pwd)
	while :; do
		if [ -f "$d/$1" ]; then
			echo "$d/$1"
			return
		fi
		if [ "$d" = "$workspace" ] || [ "$d" = / ]; then
			return
		fi
		d=$(dirname "$d")
	done
}

# go.work / go.mod の $2 の行 (go / toolchain) の値を、先頭の go を除いて返す。
# 行末のコメントと、Windows の改行の \r は除く
read_directive() {
	sed -n -e 's/\r$//' -e "s|^[[:space:]]*$2[[:space:]][[:space:]]*\\([^[:space:]/]*\\).*|\\1|p" "$1" | sed -n 1p
}

# $1 が $2 より古いバージョンか。
# sort -V は Go と同じく 1.21 < 1.21rc1 < 1.21.0 の順に並べる (英字は . より前に来る)
version_lt() {
	[ "$1" != "$2" ] && [ "$(printf '%s\n%s\n' "$1" "$2" | sort -V | sed -n 1p)" = "$1" ]
}

spec="$version"
if [ "$spec" = auto ]; then
	spec=latest
	file=
	if [ -n "$workspace" ]; then
		# go.work があれば、go コマンドはそちらの go / toolchain の行でツールチェインを選ぶ
		file=$(find_up go.work)
		if [ -z "$file" ]; then
			file=$(find_up go.mod)
		fi
	fi
	if [ -z "$file" ]; then
		echo "go.work / go.mod が無いので、最新の安定版を入れる"
	else
		toolchain=$(read_directive "$file" toolchain)
		go_line=$(read_directive "$file" go)
		toolchain_version=
		if [[ "$toolchain" =~ ^go([0-9]+\.[0-9]+(\.[0-9]+|rc[0-9]+)?)$ ]]; then
			toolchain_version="${BASH_REMATCH[1]}"
		fi
		# go コマンドは toolchain の行と go の行の新しいほうを使う。
		# toolchain の行が古い (go の行だけ上げて書き換え忘れたなど) と、入れた Go が使われないので、go の行に従う
		if [ -n "$toolchain_version" ] && [ -n "$go_line" ] && version_lt "$toolchain_version" "$go_line"; then
			echo "$file の toolchain の行 ($toolchain) は go の行 ($go_line) より古いので、go の行に従う"
			toolchain_version=
		fi
		if [ -n "$toolchain_version" ]; then
			# toolchain の行は、そのモジュールで使うツールチェインの指定なので、そのバージョンを入れる
			spec="$toolchain_version"
			echo "$file の toolchain の行 ($toolchain) の Go を入れる"
		elif [[ "$go_line" =~ ^1\.([0-9]+)(\.[0-9]+|rc[0-9]+)?$ ]] && [ "${BASH_REMATCH[1]}" -lt 21 ]; then
			# Go 1.21 より前の go の行は言語のバージョンで、必要なツールチェインを表さないので、最新を入れる
			echo "$file の go の行 ($go_line) は Go 1.21 より前なので、最新の安定版を入れる"
		elif [[ "$go_line" =~ ^([0-9]+\.[0-9]+)(\.[0-9]+)?$ ]]; then
			# go の行は必要な最低のバージョン。同じマイナーの最新のパッチを入れる (修正を取り込みつつ、マイナーは揃える)
			spec="${BASH_REMATCH[1]}"
			echo "$file の go の行 ($go_line) から、Go $spec 系の最新を入れる"
		elif [[ "$go_line" =~ ^[0-9]+\.[0-9]+rc[0-9]+$ ]]; then
			spec="$go_line"
			echo "$file の go の行 ($go_line) の Go を入れる"
		elif [ -n "$go_line$toolchain" ]; then
			echo "$file の go / toolchain の行 (go $go_line / toolchain $toolchain) に対応していない" >&2
			exit 1
		else
			echo "$file に go / toolchain の行が無いので、最新の安定版を入れる"
		fi
	fi
fi

case "$(uname -m)" in
x86_64) arch=amd64 ;;
aarch64 | arm64) arch=arm64 ;;
*)
	echo "対応していないアーキテクチャ: $(uname -m)" >&2
	exit 1
	;;
esac

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# 一覧の JSON から、linux-<arch> のアーカイブを「バージョン (先頭の go を除く)、安定版か、ファイル名、sha256」の
# タブ区切りで取り出す。jq は sbx/shell に入っている。
# stable は rc / beta でないリリースで true になる
curl -fsSL -o "$tmp/index.json" "$index_url"
jq -r --arg arch "$arch" '
	.[] | .stable as $stable | .files[]
	| select(.os == "linux" and .arch == $arch and .kind == "archive")
	| [(.version | ltrimstr("go")), $stable, .filename, .sha256] | @tsv
' "$tmp/index.json" >"$tmp/archives.tsv"

# 指定に合うバージョンを選ぶ。
# latest と X.Y は安定版だけから選び、並び順には頼らずバージョン順で最後 (最新) を取る。
# Go 1.20 以前の最初のリリースは go1.20 のように .0 が付かないので、X.Y.0 の指定は X.Y にも一致させる
line=$(
	awk -F '\t' -v spec="$spec" '
		{
			v = $1
			stable = ($2 == "true")
			if (spec == "latest") ok = stable
			else if (spec ~ /^[0-9]+\.[0-9]+$/) ok = stable && (v == spec || index(v, spec ".") == 1)
			else ok = (v == spec || (spec ~ /\.0$/ && v ".0" == spec))
			if (ok) print
		}
	' "$tmp/archives.tsv" | sort -t "$(printf '\t')" -k 1,1 -V | tail -n 1
)
if [ -z "$line" ]; then
	echo "指定 ($spec) に合う Go が go.dev に無い (linux-$arch)" >&2
	exit 1
fi
IFS=$'\t' read -r resolved _ name sum <<<"$line"
# ファイル名は URL とパスに使うので、想定した形か確かめる
if ! [[ "$name" =~ ^go[0-9A-Za-z.]+\.linux-$arch\.tar\.gz$ ]]; then
	echo "go.dev の一覧のファイル名 ($name) が想定と違う" >&2
	exit 1
fi
echo "Go $resolved (linux-$arch) を入れる"

curl -fsSL -o "$tmp/$name" "$dl/$name"
# 署名は検証しない。go.dev の一覧の sha256 で、取得したアーカイブを検証する
(cd "$tmp" && printf '%s  %s\n' "$sum" "$name" | sha256sum -c -)

rm -rf "$prefix"
mkdir -p "$prefix"
tar -xzf "$tmp/$name" -C "$prefix" --strip-components=1
# ワークスペースの go.mod の影響 (ツールチェインの切り替え) を受けないよう、ホームで確かめる
(cd "$HOME" && GOTOOLCHAIN=local "$prefix/bin/go" version)

# sandbox-persistent.sh は agent 所有なので、root でなくても追記できる。
# 後に動く go-setup などの hook も、このファイルを読み込んで go を見つける。
# go install で入れたツールは $HOME/go/bin (GOPATH の既定の bin) に入る
# shellcheck disable=SC2016
printf '%s\n' 'export PATH="$HOME/.local/share/go-install/bin:$HOME/go/bin:$PATH"' >>/etc/sandbox-persistent.sh
