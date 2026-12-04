#!/usr/bin/env bash
# ワークスペースの dprint の設定にあるプラグインをインストールし、以後は自動で取りに行かないようにする。
# dprint-setup.yaml の install hook から、agent ユーザで呼ばれる。
# ワークスペースは環境変数 WORKSPACE_DIR で受け取る

# hook は sandbox-persistent.sh を読まず、dprint を入れた kit が通した PATH が見えないので、最初に読み込む。
# dprint を入れる kit は、PATH を sandbox-persistent.sh に追記する前提 (mise など)。
# set -u より前に読むのは、このファイルが未定義の変数を参照していても止まらないようにするため
if [ -f /etc/sandbox-persistent.sh ]; then
	# shellcheck source=/dev/null
	. /etc/sandbox-persistent.sh
fi
set -euo pipefail

# runtime ではプラグインの取得元への接続を許可しないので、dprint fmt / check のたびに取りに行かせない。
# プラグインは下の dprint install で入れておく。
# sandbox-persistent.sh は agent 所有なので、root でなくても追記できる
printf '%s\n' 'export DPRINT_AUTO_INSTALL=0' >>/etc/sandbox-persistent.sh

if [ -z "${WORKSPACE_DIR:-}" ]; then
	echo "ワークスペースが無いので、dprint のプラグインのインストールを飛ばす"
	exit 0
fi
cd "$WORKSPACE_DIR"

# dprint install はカレントから上へ設定ファイルを探すが、ワークスペースの外は見ないよう、ワークスペース直下だけを見る
config=
for name in dprint.json dprint.jsonc .dprint.json .dprint.jsonc; do
	if [ -f "$name" ]; then
		config=$name
		break
	fi
done
if [ -z "$config" ]; then
	echo "dprint の設定ファイルが無いので、プラグインのインストールを飛ばす"
	exit 0
fi
if ! command -v dprint >/dev/null; then
	echo "dprint が見つからない。mise などで dprint を入れる kit を、この kit と一緒に kits に入れる" >&2
	exit 1
fi

dprint --version
dprint install --config "$config"
