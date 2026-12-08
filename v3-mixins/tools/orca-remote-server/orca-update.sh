#!/usr/bin/env bash
# Orca サーバを止めてから更新する。sandbox の中で手で実行する。
# orca-remote-server.dockerfile で /usr/local/bin/orca-update に入れる。
# 入れ替えは install hook と同じ install.sh で行う。
#
# 動いているサーバのファイルを入れ替えると、サーバがあとから読み込むファイル (未読み込みのモジュール、
# 新しいターミナルの補助プロセス、版ごとにパスの変わる同梱の node) が新しい版を指して壊れうるので、先に止める。
# サーバを止めると、その上のターミナルやエージェントも使えなくなるので、確認してから進める。
# サーバの起動は startup hook に任せ、更新後は sandbox の再起動を案内する
#
# 使い方: orca-update [-y] [<version>]
#   -y:        確認を飛ばす
#   <version>: latest か X.Y.Z (既定: latest)
set -euo pipefail

usage() {
	echo "使い方: orca-update [-y] [<latest|X.Y.Z>]" >&2
	exit 1
}

yes=
version=
for arg in "$@"; do
	case "$arg" in
	-y | --yes) yes=1 ;;
	-*)
		# install.sh と同じ形の --version=... で渡されても受け付ける
		if [[ "$arg" == --version=* ]] && [ -z "$version" ]; then
			version="${arg#--version=}"
		else
			usage
		fi
		;;
	*)
		if [ -n "$version" ]; then
			usage
		fi
		version="$arg"
		;;
	esac
done
version="${version:-latest}"

# install.sh / serve.sh と揃える
prefix="$HOME/.local/share/orca-remote-server"

# サーバ (orcad の serve) のプロセスか。serve.sh の二重起動の判定と同じ見方をする
is_server() {
	local cmdline
	cmdline=$(tr '\0' ' ' <"/proc/$1/cmdline" 2>/dev/null || true)
	[[ "$cmdline" == */orcad/*serve* ]]
}

# Orca のターミナルの中で実行されると、サーバを止めた時点でこのプロセスも端末ごと終わり、更新が途中で止まる。
# 親をたどってサーバがあれば、実行しない
p=$$
while [ "$p" -gt 1 ]; do
	if is_server "$p"; then
		echo "Orca のターミナルからは実行できません (サーバを止めるとこのターミナルも閉じるため)。" >&2
		echo "ホストから sbx exec -it <sandbox> bash などで sandbox に入って実行してください。" >&2
		exit 1
	fi
	p=$(awk '/^PPid:/ { print $2 }' "/proc/$p/status" 2>/dev/null || echo 0)
	p="${p:-0}"
done

if [ -z "$yes" ]; then
	if [ ! -t 0 ]; then
		echo "確認のための端末がありません。確認を飛ばすときは -y を付けてください。" >&2
		exit 1
	fi
	echo "Orca サーバを止めてから更新します ($version)。"
	echo "サーバの上で動いているターミナルやエージェントは、sandbox を再起動するまで使えなくなります。"
	read -r -p "続けますか? [y/N] " answer
	case "$answer" in
	[yY] | [yY][eE][sS]) ;;
	*)
		echo "中止しました。"
		exit 1
		;;
	esac
fi

# サーバと、サーバが同梱の node で起動した補助プロセスは、どれもインストール先のパスをコマンドラインに含む。
# pkill -f のパターンは正規表現だが、パスの . が任意の 1 文字に一致するだけなので、そのまま使う
if pgrep -f -- "$prefix/" >/dev/null; then
	echo "Orca サーバを止めます。"
	pkill -TERM -f -- "$prefix/" || true
	for _ in $(seq 1 20); do
		if ! pgrep -f -- "$prefix/" >/dev/null; then
			break
		fi
		sleep 0.5
	done
	if pgrep -f -- "$prefix/" >/dev/null; then
		echo "10 秒待っても止まらないので、強制終了します。"
		pkill -KILL -f -- "$prefix/" || true
	fi
fi

# install.sh は最後に入れ替えるので、途中で失敗しても元の版が残る
if ! bash /usr/local/lib/sbx-kits/orca-remote-server/install.sh "--version=$version"; then
	echo >&2
	echo "更新に失敗しました。元の版のままなので、ホストで sandbox を再起動すればサーバが起動します。" >&2
	echo "  sbx stop <sandbox> && sbx run -d --name <sandbox>" >&2
	exit 1
fi

echo
echo "更新が完了しました。Orca サーバは止まっているので、ホストで sandbox を再起動してください。"
echo "  sbx stop <sandbox> && sbx run -d --name <sandbox>"
