#!/usr/bin/env bash
# Rust のツールチェインを入れ、依存 crate を取得する。
# rust-setup.yaml の install hook から、agent ユーザで、kit の args を引数にして呼ばれる。
#
# ツールチェインは、dir からワークスペースのルートまでさかのぼって最初に見つかったツールチェインのファイル
# (rust-toolchain.toml / rust-toolchain) に従い、無ければ stable を minimal プロファイル
# (rustc / cargo / rust-std だけ) で入れて既定にする。
#
# 使い方: install.sh [--dir=<dir>]
#   --dir: Cargo.toml のあるディレクトリ (ワークスペースからの相対パス、既定: .)

# hook は sandbox-persistent.sh を読まず、rustup-install が通した PATH (~/.cargo/bin) が見えないので、最初に読み込む。
# set -u より前に読むのは、このファイルが未定義の変数を参照していても止まらないようにするため
if [ -f /etc/sandbox-persistent.sh ]; then
	# shellcheck source=/dev/null
	. /etc/sandbox-persistent.sh
fi
set -eu

# hook は sandbox に無い変数も空文字で渡す (SSL_CERT_DIR="" など)。
# rustup / cargo が使う OpenSSL は空の SSL_CERT_DIR を読もうとして invalid directory で失敗するので、
# 空のものは未設定に戻し、既定の証明書ストア (sbx がプロキシの CA を入れている) を使わせる
for v in SSL_CERT_FILE SSL_CERT_DIR; do
	if [ -z "${!v:-}" ]; then
		unset "$v"
	fi
done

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

# ツールチェインのファイルを、dir からワークスペースのルートまでさかのぼって探す。
# rustup も同じ順に探すが、ワークスペースの外までさかのぼるので、どのファイルに従うかをここで決めて表示する
find_toolchain_file() {
	local d=$1 f
	while :; do
		for f in rust-toolchain.toml rust-toolchain; do
			if [ -f "$d/$f" ]; then
				echo "$d/$f"
				return
			fi
		done
		# WORKSPACE_DIR と文字列が一致しない (末尾の / など) ときも、/ で止める
		if [ "$d" = "${WORKSPACE_DIR%/}" ] || [ "$d" = / ]; then
			return
		fi
		d=$(dirname "$d")
	done
}

toolchain_file=
if [ -n "${WORKSPACE_DIR:-}" ]; then
	# 既定値の . は必ずあるので、無いのは dir を明示したときだけ。設定のミスとして止める
	if [ ! -d "$WORKSPACE_DIR/$dir" ]; then
		echo "dir 引数のディレクトリ ($dir) がワークスペースに無い" >&2
		exit 1
	fi
	cd "$WORKSPACE_DIR/$dir"
	toolchain_file=$(find_toolchain_file "$PWD")
fi

if [ -n "$toolchain_file" ]; then
	echo "$toolchain_file のツールチェインを入れる"
	# 引数なしの toolchain install は、カレントで有効なツールチェインのファイルの
	# channel / components / targets / profile をそのまま入れる。
	# 既定のツールチェインは設定しない (プロジェクトの外で、プロジェクトと違うことに気づかず使われないように)
	rustup toolchain install
else
	echo "ツールチェインのファイルが無いので、stable を minimal プロファイルで入れる"
	# rustup set profile はグローバルな設定を変えるので使わず、このインストールにだけ指定する
	rustup toolchain install stable --profile minimal
	rustup default stable
fi

# rustup の proxy で cargo / rustc が動くことを確かめる (ファイルのツールチェインが使われる)
cargo --version
rustc --version

# cargo は Cargo.toml を親へさかのぼって探すので、dir に無いときに無関係な親のプロジェクトを取得しないよう、ここで確かめる
if [ -z "${WORKSPACE_DIR:-}" ] || [ ! -f Cargo.toml ]; then
	echo "Cargo.toml が無いので、依存 crate の取得を飛ばす"
	exit 0
fi

# Cargo.lock は Cargo のワークスペースのルートにあるので、メンバーの crate からはルートを引いて確かめる。
# Cargo.lock があるときは、書き換えないよう --locked で取得する
root=$(dirname "$(cargo locate-project --workspace --message-format plain)")
if [ -f "$root/Cargo.lock" ]; then set -- --locked; else set --; fi

echo "cargo fetch $*"
cargo fetch "$@"
