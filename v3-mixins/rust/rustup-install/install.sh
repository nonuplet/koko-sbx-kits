#!/usr/bin/env bash
# rustup を公式のインストーラで入れ、PATH に追加する。
# rustup-install.yaml の install hook から、agent ユーザで呼ばれる。
#
# ツールチェインはプロジェクトのディレクトリで決まるので、ここでは入れず (--default-toolchain none)、rust-setup に任せる
set -euo pipefail

# 公式の手順 (https://rustup.rs) のとおりに入れる。
# シェルのプロファイルは触らせず (--no-modify-path)、PATH は sandbox-persistent.sh で通す。
# 最後に、入った rustup のバージョンをログに出す
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path --default-toolchain none
"$HOME/.cargo/bin/rustup" --version

# sandbox-persistent.sh は agent 所有なので、root でなくても追記できる。
# cargo install で入れたツールも ~/.cargo/bin に入る
# shellcheck disable=SC2016
printf '%s\n' 'export PATH="$HOME/.cargo/bin:$PATH"' >>/etc/sandbox-persistent.sh
