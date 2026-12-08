#!/usr/bin/env bash
# Orca の environment recipe の destroy。sbx-create.sh が作った sandbox を消す。
#
# Orca は標準入力に JSON (instanceId と、create が成功していれば recipeResult) を渡す。
# sandbox の名前は recipeResult.userData.sandbox から取り、無ければ (create の失敗・タイムアウト)
# sbx-create.sh と同じく ORCA_VM_INSTANCE_ID から作り直す
set -euo pipefail

# shellcheck source=/dev/null
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"

# 手で実行したときに標準入力の待ちで止まらないよう、端末なら読まない
payload=
if [ ! -t 0 ]; then
	payload=$(cat)
fi

name=
if [ -n "$payload" ]; then
	name=$(jq -r '.recipeResult.userData.sandbox // empty' <<<"$payload" || true)
fi
if [ -z "$name" ]; then
	name=$(sandbox_name)
fi

# 既に無ければ何もしない (create の途中で消えた、手で消したなど)
if ! sbx ls --json | jq -e --arg n "$name" 'any(.[]; .name == $n)' >/dev/null; then
	log "sandbox $name は無いので、何もしない"
	exit 0
fi

# --force で destroy の plan を承認し、動いている sandbox もそのまま消す
log "sandbox $name を消す"
sbx env rm --force --name "$name" "$ENV_FILE" >&2
