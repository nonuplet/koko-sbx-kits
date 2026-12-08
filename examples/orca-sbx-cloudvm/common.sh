# shellcheck shell=bash
# 変数は読み込む側で使う
# shellcheck disable=SC2034
# sbx-create.sh / sbx-destroy.sh から読み込む、共通の値と関数。
#
# Orca は recipe のスクリプトに、以下のような変数を渡す (create / suspend / resume / destroy で共通)
#   ORCA_VM_INSTANCE_ID                  一意な ID。orca-<uuid> の形で、どのステップでも同じ値
#   ORCA_RECIPE_ID                       レシピの id
#   ORCA_WORKSPACE_ID / ORCA_WORKSPACE_NAME
#   ORCA_REPO_PATH                       ローカルにあるリポジトリのパス
#   ORCA_REPO_URL / ORCA_REPO_BRANCH / ORCA_REPO_REF / ORCA_REPO_REF_HEAD
#   ORCA_VM_MODE
#   ORCA_RECIPE_RESULT_SCHEMA_VERSION    create の出力 JSON に要求されるスキーマのバージョン

# sandbox の中で Orca サーバが待ち受けるポート。orca-remote-server の port と、sbxenv の ports の sandbox に揃える
INNER_PORT=16768

# sbxenv はこのファイルと同じディレクトリに置く
ENV_FILE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/orca-cloudvm.sbxenv.yaml"

log() {
	printf '%s\n' "$*" >&2
}

# sandbox の名前を ORCA_VM_INSTANCE_ID から決める。
# destroy は create の結果を受け取れないこと (create の失敗・タイムアウト) があるので、
# 同じ変数から同じ名前を作り直せるようにしておく。
# 名前が長くなりすぎないよう、プロジェクト名は 20 文字、ID は先頭 8 文字に切る
sandbox_name() {
	local id project
	id="${ORCA_VM_INSTANCE_ID:?ORCA_VM_INSTANCE_ID が設定されていない}"
	id="${id#orca-}"
	# printf で改行を付けずに渡す (basename の出力の改行が - に変わるのを避ける)
	project=$(printf '%s' "$(basename "${ORCA_REPO_PATH:-repo}")" | tr '[:upper:]' '[:lower:]' | tr -c 'a-z0-9-' '-' | cut -c1-20)
	project="${project#"${project%%[!-]*}"}"
	project="${project%"${project##*[!-]}"}"
	printf 'orca-%s-%s\n' "${project:-repo}" "${id:0:8}"
}
