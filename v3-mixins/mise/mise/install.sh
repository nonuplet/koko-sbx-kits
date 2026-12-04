#!/usr/bin/env bash
# mise を公式のインストーラで入れて PATH などを sandbox-persistent.sh に追記し、
# ワークスペースの mise の設定にあるツールチェインをインストールする。
# mise.yaml の install hook から、agent ユーザで呼ばれる。
#
# 使い方: install.sh [--version=<latest|x.y.z>]
# ワークスペースは環境変数 WORKSPACE_DIR で受け取る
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

# インストーラは MISE_VERSION が無ければ、mise.jdx.dev/releases.tsv から公開後 24h 経った最新版を選ぶ。
# シェルへの組み込み方の案内は、PATH を sandbox-persistent.sh で通すので出さない (MISE_INSTALL_HELP=0)。
# pipefail なので、curl が失敗したときに sh が空のスクリプトを成功させても止まる
if [ "$version" != latest ]; then
	export MISE_VERSION="v$version"
fi
curl -fsSL https://mise.run | MISE_INSTALL_HELP=0 sh
mise="$HOME/.local/bin/mise"
"$mise" --version

# sandbox-persistent.sh は agent 所有なので、root でなくても追記できる。
# エージェントのシェルは対話的でなく mise activate が効かないので、shims を PATH に通す。
# ワークスペースの設定ファイルは信頼済みにする。信頼していない mise.toml があると、
# shims もツールのバージョンを決められずに失敗するため
{
	# shellcheck disable=SC2016
	printf '%s\n' 'export PATH="$HOME/.local/share/mise/shims:$HOME/.local/bin:$PATH"'
	if [ -n "${WORKSPACE_DIR:-}" ]; then
		printf 'export MISE_TRUSTED_CONFIG_PATHS=%q\n' "$WORKSPACE_DIR"
	fi
} >>/etc/sandbox-persistent.sh

if [ -z "${WORKSPACE_DIR:-}" ]; then
	echo "ワークスペースが無いので、ツールチェインのインストールを飛ばす"
	exit 0
fi

# mise install はカレントから上へ設定ファイル (mise.toml、.tool-versions など) を探すので、ワークスペースで実行する。
# 設定ファイルが無ければ何も入れずに終わる。
# hook は sandbox-persistent.sh を読まないので、信頼の設定はここでも渡す。
# 確認を求められても止まらないよう、MISE_YES で全部 yes にする
cd "$WORKSPACE_DIR"
MISE_TRUSTED_CONFIG_PATHS="$WORKSPACE_DIR" MISE_YES=1 "$mise" install
