#!/usr/bin/env bash
# Orca サーバを更新する。sandbox の中で手で実行する。
# orca-remote-server.dockerfile で /usr/local/bin/orca-update に入れる。
# 中身は install hook と同じ install.sh で、ここでは引数を受け付けやすくしているだけ
#
# 使い方: orca-update [<version>]
#   <version>: latest か X.Y.Z (既定: latest)
set -euo pipefail

if [ $# -gt 1 ]; then
	echo "使い方: orca-update [<latest|X.Y.Z>]" >&2
	exit 1
fi
version="${1:-latest}"
# install.sh と同じ形の --version=... で渡されても受け付ける
version="${version#--version=}"

bash /usr/local/lib/sbx-kits/orca-remote-server/install.sh "--version=$version"

echo
echo "更新完了しました。反映するには、ホストで sandbox を再起動してください。"
