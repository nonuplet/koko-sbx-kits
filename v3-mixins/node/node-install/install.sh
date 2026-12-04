#!/usr/bin/env bash
# nodejs.org の Linux 版の Node.js を agent ユーザのディレクトリに入れて PATH に追加し、
# 引数か package.json の packageManager で指定されたパッケージマネージャを npm で入れる。
# node-install.yaml の install hook から、agent ユーザで、kit の args を引数にして呼ばれる。
#
# 使い方: install.sh [--version=<auto|lts|latest|N|N.N|N.N.N>] [--dir=<dir>] [--package-manager=<auto|none|name[@version]>]
#   --version:         入れる Node.js のバージョン (既定: auto)
#   --dir:             package.json のあるディレクトリ (ワークスペースからの相対パス、既定: .)
#   --package-manager: auto は package.json の packageManager に従う。none は入れない (既定: auto)
# ワークスペースは環境変数 WORKSPACE_DIR で受け取る
set -euo pipefail

version=auto
dir=.
package_manager=auto
for arg in "$@"; do
	case "$arg" in
	--version=*) version="${arg#*=}" ;;
	--dir=*) dir="${arg#*=}" ;;
	--package-manager=*) package_manager="${arg#*=}" ;;
	*)
		echo "不明な引数: $arg" >&2
		exit 1
		;;
	esac
done

dist=https://nodejs.org/dist
# agent の所有にして、npm install -g を sudo なしで使えるようにする (npm のグローバルの prefix はこのディレクトリになる)
prefix="$HOME/.local/share/node-install"

workspace=
if [ -n "${WORKSPACE_DIR:-}" ]; then
	# 既定値の . は必ずあるので、無いのは dir を明示したときだけ。設定のミスとして止める
	if [ ! -d "$WORKSPACE_DIR/$dir" ]; then
		echo "dir 引数のディレクトリ ($dir) がワークスペースに無い" >&2
		exit 1
	fi
	workspace=$(cd "$WORKSPACE_DIR" && pwd)
fi

# .node-version / .nvmrc を、dir からワークスペースのルートまでさかのぼって探す。
# モノレポでは、ルートにだけ置かれていることが多いため
find_version_file() {
	local d
	d=$(cd "$workspace/$dir" && pwd)
	while :; do
		for f in .node-version .nvmrc; do
			if [ -f "$d/$f" ]; then
				echo "$d/$f"
				return
			fi
		done
		if [ "$d" = "$workspace" ] || [ "$d" = / ]; then
			return
		fi
		d=$(dirname "$d")
	done
}

# バージョンの指定を、lts / latest / lts/<codename> / 数字の前方一致 のどれかにそろえる。
# .nvmrc は nvm の書き方 (v22、lts/*、lts/iron、node など。# 以降はコメント) を受け付ける
normalize_spec() {
	local s="${1,,}"
	s="${s#v}"
	case "$s" in
	lts | lts/\*) echo lts ;;
	latest | node | current | stable) echo latest ;;
	*)
		# lts/<codename> と数字だけを受け付ける。nvm の lts/-1 などは、nodejs.org に無いと誤解させないよう、ここで弾く
		if [[ "$s" =~ ^lts/[a-z]+$ ]] || [[ "$s" =~ ^[0-9]+(\.[0-9]+){0,2}$ ]]; then
			echo "$s"
		else
			echo "対応していないバージョンの指定: $1" >&2
			return 1
		fi
		;;
	esac
}

spec="$version"
if [ "$spec" = auto ]; then
	spec=lts
	if [ -n "$workspace" ]; then
		file=$(find_version_file)
		if [ -n "$file" ]; then
			# 最初の空でない行を、コメントと前後の空白を除いて読む。
			# Windows のエディタで保存すると先頭に BOM が付くことがあるので、それも除く
			value=$(sed -e '1s/^\xEF\xBB\xBF//' -e 's/#.*//' -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' -e '/^$/d' "$file" | sed -n 1p)
			if [ -z "$value" ]; then
				echo "$file にバージョンが書かれていない" >&2
				exit 1
			fi
			echo "$file のバージョン ($value) を使う"
			spec="$value"
		else
			echo ".node-version / .nvmrc が無いので、最新の LTS を入れる"
		fi
	fi
fi
spec=$(normalize_spec "$spec")

case "$(uname -m)" in
x86_64) arch=x64 ;;
aarch64 | arm64) arch=arm64 ;;
*)
	echo "対応していないアーキテクチャ: $(uname -m)" >&2
	exit 1
	;;
esac

# index.tab はタブ区切りで、列は version, date, files, ..., lts (10 列目、LTS でなければ -), security の順。
# alpha などのプレリリースも載っているので、x.y.z の形のものだけを候補にする。
# 並び順には頼らず、候補をバージョン順に並べて最後 (最新) を取る
resolved=$(
	curl -fsSL "$dist/index.tab" | awk -F '\t' -v spec="$spec" -v file="linux-$arch" '
		NR == 1 { next }
		$1 !~ /^v[0-9]+\.[0-9]+\.[0-9]+$/ { next }
		index("," $3 ",", "," file ",") == 0 { next }
		{
			v = substr($1, 2)
			lts = tolower($10)
			if (spec == "latest") ok = 1
			else if (spec == "lts") ok = (lts != "-")
			else if (spec ~ /^lts\//) ok = (lts == substr(spec, 5))
			else ok = (v == spec || index(v, spec ".") == 1)
			if (ok) print v
		}
	' | sort -V | tail -n 1
)
if [ -z "$resolved" ]; then
	echo "指定 ($spec) に合う Node.js が nodejs.org に無い (linux-$arch)" >&2
	exit 1
fi
echo "Node.js v$resolved (linux-$arch) を入れる"

# .tar.xz だと xz-utils が要るので、.tar.gz を取る
name="node-v$resolved-linux-$arch"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsSL -o "$tmp/$name.tar.gz" "$dist/v$resolved/$name.tar.gz"
curl -fsSL -o "$tmp/SHASUMS256.txt" "$dist/v$resolved/SHASUMS256.txt"
# SHASUMS256.txt の署名 (SHASUMS256.txt.sig) は検証しない。gpg と Node.js のリリース担当者の鍵が要るため
if ! grep "  $name.tar.gz\$" "$tmp/SHASUMS256.txt" >"$tmp/sum.txt"; then
	echo "SHASUMS256.txt に $name.tar.gz が無い" >&2
	exit 1
fi
(cd "$tmp" && sha256sum -c sum.txt)

rm -rf "$prefix"
mkdir -p "$prefix"
tar -xzf "$tmp/$name.tar.gz" -C "$prefix" --strip-components=1
"$prefix/bin/node" --version

# sandbox-persistent.sh は agent 所有なので、root でなくても追記できる。
# 後に動く node-setup などの hook も、このファイルを読み込んで node を見つける
# shellcheck disable=SC2016
printf '%s\n' 'export PATH="$HOME/.local/share/node-install/bin:$PATH"' >>/etc/sandbox-persistent.sh
export PATH="$prefix/bin:$PATH"

if [ "$package_manager" = none ]; then
	echo "package-manager が none なので、パッケージマネージャのインストールを飛ばす"
	exit 0
fi

# 入れるのは、引数か package.json の packageManager で明示されたものだけ。
# lockfile から推測すると、バージョンが分からず最新版を入れることになり、
# lockfile の形式が合わずに (pnpm の v6 と v9 など) 後の node-setup の --frozen-lockfile が失敗しうるため
has_package_json=false
json_spec=
if [ -n "$workspace" ] && [ -f "$workspace/$dir/package.json" ]; then
	has_package_json=true
	# "pnpm@9.0.0+sha512.xxx" の形。+ 以降のハッシュは npm install では使わないので落とす
	json_spec=$(cd "$workspace/$dir" && node -p "String(require('./package.json').packageManager || '')")
	json_spec="${json_spec%%+*}"
fi

if [ "$package_manager" != auto ]; then
	from="package-manager 引数"
	pm_spec="$package_manager"
	# 引数にバージョンが無く、package.json が同じパッケージマネージャを指定していれば、そのバージョンに合わせる
	if [[ "$pm_spec" != *@* ]] && [[ "$json_spec" == "$pm_spec"@* ]]; then
		from="package.json の packageManager"
		pm_spec="$json_spec"
		echo "package-manager 引数にバージョンが無いので、package.json の packageManager ($pm_spec) に合わせる"
	fi
else
	from="package.json の packageManager"
	if [ "$has_package_json" = false ]; then
		echo "package.json が無いので、パッケージマネージャのインストールを飛ばす"
		exit 0
	fi
	pm_spec="$json_spec"
	if [ -z "$pm_spec" ]; then
		echo "package.json に packageManager が無いので、パッケージマネージャのインストールを飛ばす"
		for lock in pnpm-lock.yaml yarn.lock bun.lock bun.lockb; do
			if [ -f "$workspace/$dir/$lock" ]; then
				echo "警告: $lock があるが、lockfile からはパッケージマネージャを入れない。package.json の packageManager か、この kit の packageManager 引数で指定する" >&2
				break
			fi
		done
		exit 0
	fi
fi

pm="${pm_spec%%@*}"
pm_version=
if [[ "$pm_spec" == *@* ]]; then
	pm_version="${pm_spec#*@}"
fi
# 値は npm install の引数に入るので、バージョンの形だけを受け付ける (URL の指定などには対応しない)。
# 引数では 9 や 9.15 のような途中までの指定も受け付け、npm がその範囲の最新を選ぶ
if [ -n "$pm_version" ] && ! [[ "$pm_version" =~ ^[0-9]+(\.[0-9]+){0,2}(-[0-9A-Za-z.-]+)?$ ]]; then
	echo "$from のバージョン ($pm_version) には対応していない" >&2
	exit 1
fi

# バージョンの無い npm は、Node.js に同梱のものを使う。
# npm install -g npm で最新を入れると、古い Node.js では動かない npm に置き換わることがあるため
if [ "$pm" = npm ] && [ -z "$pm_version" ]; then
	echo "npm は Node.js に同梱のものを使う"
	npm --version
	exit 0
fi

case "$pm" in
npm | pnpm | bun) pkg="$pm" ;;
yarn)
	# yarn 1 と 2 以降は lockfile の形式も node_modules の作り方も違うので、バージョンが無いときはどちらも選ばずに止める
	# (npm の yarn パッケージの最新は yarn 1 だが、yarn 2 以降のつもりで書かれることもあるため)
	if [ -z "$pm_version" ]; then
		echo "$from の yarn にバージョンが無い。yarn 1 と 2 以降のどちらを入れるか決められないので、yarn@1 や yarn@4 のように指定する" >&2
		exit 1
	fi
	# npm の yarn パッケージは yarn 1 (classic) だけ。2 以降 (berry) は、単体で動く @yarnpkg/cli-dist を入れる
	if [ "${pm_version%%.*}" = 1 ]; then
		pkg=yarn
	else
		pkg=@yarnpkg/cli-dist
	fi
	;;
*)
	echo "$from ($pm) には対応していない" >&2
	exit 1
	;;
esac
if [ -n "$pm_version" ]; then
	pkg="$pkg@$pm_version"
fi

# ワークスペースの .npmrc (別のレジストリの指定など) を読ませないよう、ホームで実行する
cd "$HOME"
echo "npm install -g $pkg"
npm install -g "$pkg"
"$pm" --version
