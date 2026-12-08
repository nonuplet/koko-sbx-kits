#!/usr/bin/env bash
# Orca の environment recipe の create。
# sbxenv (orca-cloudvm.sbxenv.yaml) から sandbox を作り、中で動く Orca サーバのペアリング URL を発行して、
# recipe の結果 (schemaVersion 1) の JSON を 1 つだけ標準出力に出す。
#
# Orca サーバは orca-remote-server kit の startup hook が起動したものを使う
# (orca-ide serve --recipe-json を別に起動すると、kit のサーバとポートがぶつかる)。
# ペアリング URL は orca-pair で、ホスト側のポートを接続先にして発行する。
# pairingCode には orca-pair が出す orca://pair?... をそのまま入れる
set -euo pipefail

# shellcheck source=/dev/null
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"

# 標準出力は最後の JSON だけにする。sbx の出力などが混ざると Orca が結果を読めないので、
# 元の標準出力を 3 に退避し、それ以外はすべて標準エラーに流す
exec 3>&1 1>&2

name=$(sandbox_name)
log "sandbox $name を作る (instance: $ORCA_VM_INSTANCE_ID, 要求された schema: ${ORCA_RECIPE_RESULT_SCHEMA_VERSION:-なし})"

# 失敗したら sandbox を消す。sbx env create が sandbox を作る前に失敗しても、
# sandbox に紐づく secret などが残ることがあるので、sbx env rm で片付ける。
# Orca のタイムアウトで止められたときはここが動かないので、destroy (sbx-destroy.sh) で消す
succeeded=false
cleanup() {
	local rc=$?
	if [ "$succeeded" != true ]; then
		log "失敗したので、Orca サーバのログを表示して sandbox $name を消す"
		# shellcheck disable=SC2016
		sbx exec "$name" -- bash -c 'tail -n 50 "$HOME/.local/state/orca-remote-server/serve.log"' || true
		sbx env rm --force --name "$name" "$ENV_FILE" || true
	fi
	exit "$rc"
}
trap cleanup EXIT

# 対話なしで作るので、--force で plan を承認する
sbx env create --force --name "$name" "$ENV_FILE"

# --workdir を付けない sbx exec は primary workspace (clone モードでは sandbox の中の clone) で動く。
# sandbox が止まっていれば、ここで起動される
project_root=$(sbx exec "$name" -- pwd)
log "projectRoot: $project_root"

# Orca サーバは startup hook (background) で起動するので、待ち受けるまで待つ
for i in $(seq 1 60); do
	if sbx exec "$name" -- bash -c "exec 3<>/dev/tcp/127.0.0.1/$INNER_PORT" 2>/dev/null; then
		break
	fi
	if [ "$i" -eq 60 ]; then
		log "Orca サーバが $INNER_PORT で待ち受けなかった"
		exit 1
	fi
	sleep 2
done

# ホスト側のポートは sbx が選ぶので、sandbox を起動した後に調べる。
# 止まっている sandbox のポートは inactive で残るので、0 や空の番号は飛ばす
host_port=
for i in $(seq 1 30); do
	host_port=$(sbx port ls "$name" --json | jq -r --arg p "$INNER_PORT" '
		[.[] | select((.sandbox_port | tostring) == $p) | .host_port | select(. != null and (tostring | tonumber) > 0)]
		| first // empty')
	if [ -n "$host_port" ]; then
		break
	fi
	if [ "$i" -eq 30 ]; then
		log "sandbox の $INNER_PORT に対応するホスト側のポートが見つからなかった:"
		sbx port ls "$name" || true
		exit 1
	fi
	sleep 1
done
log "ホスト側のポート: $host_port"

pairing_url=$(sbx exec "$name" -- orca-pair "127.0.0.1:$host_port")

jq -nc \
	--arg code "$pairing_url" \
	--arg root "$project_root" \
	--arg sandbox "$name" \
	--argjson hostPort "$host_port" \
	'{schemaVersion: 1, pairingCode: $code, projectRoot: $root, userData: {sandbox: $sandbox, hostPort: $hostPort}}' >&3

succeeded=true
