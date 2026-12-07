#!/usr/bin/env bash
# Orca サーバの新しいペアリング URL を発行し、URL だけを標準出力に出す。
# orca-remote-server.dockerfile で /usr/local/bin/orca-pair に入れる。
# ペアリングコードは使い捨てなので、serve.log に残る起動時の URL ではなく、実行のたびに発行し直す。
# URL だけを出すので、クリップボードのコマンドなどにそのまま渡せる
#
# 使い方: orca-pair [<address>]
#   <address>: ペアリング URL に書き込む接続先 (既定: kit の pairingAddress。serve.sh が起動時に保存する)
set -euo pipefail

if [ $# -gt 1 ]; then
	echo "使い方: orca-pair [<address>]" >&2
	exit 1
fi

# install.sh / serve.sh と揃える
bin="$HOME/.local/share/orca-remote-server/bin/orca-ide"
address_file="$HOME/.local/state/orca-remote-server/pairing-address"

if [ ! -x "$bin" ]; then
	echo "$bin が見つかりませんでした。Orca サーバが入っていません" >&2
	exit 1
fi

address="${1:-}"
if [ -z "$address" ] && [ -f "$address_file" ]; then
	address=$(cat "$address_file")
fi
address="${address:-127.0.0.1}"

out=$("$bin" pair --address "$address" 2>&1) || {
	echo "orca-ide pair が失敗しました:" >&2
	echo "$out" >&2
	exit 1
}

# 出力の形は serve の「Pairing URL: orca://pair?code=...」と同じと想定している (未確認)。
# URL が見つからなければ、出力をそのまま見せる
url=$(grep -o 'orca://pair?[^[:space:]]*' <<<"$out" | tail -n 1 || true)
if [ -z "$url" ]; then
	echo "orca-ide pair の出力にペアリング URL がありません:" >&2
	echo "$out" >&2
	exit 1
fi
echo "$url"
