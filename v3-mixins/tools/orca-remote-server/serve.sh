#!/usr/bin/env bash
# Orca サーバ (orca-ide serve) を起動する。
# orca-remote-server.yaml の startup hook (background) から、agent ユーザで、kit の args を引数にして呼ばれる。
# サーバの出力は ~/.local/state/orca-remote-server/serve.log に追記し、ペアリング URL もここに出る。
# プロセスは sandbox の stop で消えるので、起動のたびに立ち上げ直す
#
# 使い方: serve.sh [--port=<port>] [--pairing-address=<addr>]
#   --port:            sandbox の中で待ち受けるポート (既定: 16768)
#   --pairing-address: ペアリング URL に書き込む接続先 (既定: 127.0.0.1)

# サーバから開くターミナルやエージェントにも、他の kit が通した PATH などを引き継ぐため、最初に読み込む。
# set -u より前に読むのは、このファイルが未定義の変数を参照していても止まらないようにするため
if [ -f /etc/sandbox-persistent.sh ]; then
	# shellcheck source=/dev/null
	. /etc/sandbox-persistent.sh
fi
set -euo pipefail

# Orca のサーバは、開くターミナルのシェルを SHELL で決める。
# startup hook では SHELL=/bin/sh になっていて、そのままだとターミナルが sh で開くので、
# 空かどうかに関わらず、agent ユーザのログインシェルで上書きして渡す (下の exec)
login_shell=$(getent passwd "$(id -u)" | cut -d: -f7 || true)
login_shell="${login_shell:-/bin/bash}"

port=16768
pairing_address=127.0.0.1
for arg in "$@"; do
	case "$arg" in
	--port=*) port="${arg#*=}" ;;
	--pairing-address=*) pairing_address="${arg#*=}" ;;
	*)
		echo "不明な引数: $arg" >&2
		exit 1
		;;
	esac
done

# install.sh と揃える
bin="$HOME/.local/share/orca-remote-server/bin/orca-ide"
state="$HOME/.local/state/orca-remote-server"
log="$state/serve.log"
pidfile="$state/serve.pid"
mkdir -p "$state"

if [ ! -x "$bin" ]; then
	echo "$bin が無いので、Orca サーバを起動しない" >>"$log"
	exit 0
fi

# kit の args の pattern では桁数しか絞れないので、範囲はここで確かめる。
# background の hook なので、エラーはログにも残す
if ! [[ "$port" =~ ^[0-9]+$ ]] || [ "$port" -lt 1 ] || [ "$port" -gt 65535 ]; then
	echo "port は 1〜65535 で指定する: $port" | tee -a "$log" >&2
	exit 1
fi

# startup hook は起動のたびに動くので、二重に起動しない。
# 保存した pid は exec する前の serve.sh の pid で、起動の手順は毎回同じなので、
# stop / start の後にこの serve.sh 自身が同じ pid になることがある。自分の pid なら飛ばし、
# 別のプロセスに使われていることもあるので、サーバ (orcad の serve) のコマンドラインかも確かめる
if [ -f "$pidfile" ]; then
	pid=$(cat "$pidfile")
	if [ -n "$pid" ] && [ "$pid" != "$$" ]; then
		cmdline=$(tr '\0' ' ' <"/proc/$pid/cmdline" 2>/dev/null || true)
		if [[ "$cmdline" == */orcad/*serve* ]]; then
			echo "Orca サーバは起動済み (pid $pid)" >>"$log"
			exit 0
		fi
	fi
fi

echo "$$" >"$pidfile"
# orca-pair が同じ接続先でペアリングを発行し直せるよう、保存しておく。
# serve はポートの無い接続先に自分の待ち受けポートを補うが、別のプロセスの orca-ide pair がそれを知っているかは
# 分からない (Orca の既定の 6768 を補うと、ホストのデスクトップ版の Orca を指してしまう)。
# ポートが無ければ、ここで付けて保存する (pairingAddress の pattern は [ ] を許さないので、: があればポート付き)
pair_address="$pairing_address"
if [[ "$pair_address" != *:* ]]; then
	pair_address="$pair_address:$port"
fi
printf '%s\n' "$pair_address" >"$state/pairing-address"
printf '=== %s: orca-ide serve を起動する (port %s, pairing address %s, shell %s)\n' "$(date -Is)" "$port" "$pairing_address" "$login_shell" >>"$log"

# --bind 0.0.0.0 にするのは、公開したポートへの通信が sandbox のどのインターフェースに届くか分からないため (未確認)。
# exec で置き換え、env もコマンドを exec するので、pidfile の pid がそのままサーバの pid になる
exec env SHELL="$login_shell" "$bin" serve \
	--bind 0.0.0.0 \
	--port "$port" \
	--pairing-address "$pairing_address" \
	>>"$log" 2>&1 </dev/null
