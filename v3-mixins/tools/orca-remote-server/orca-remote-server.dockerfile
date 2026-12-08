FROM scratch
COPY install.sh /usr/local/lib/sbx-kits/orca-remote-server/install.sh
COPY serve.sh /usr/local/lib/sbx-kits/orca-remote-server/serve.sh
# 更新とペアリングは手で実行するので、PATH の通った場所に実行権限付きで置く
COPY --chmod=0755 orca-update.sh /usr/local/bin/orca-update
COPY --chmod=0755 orca-pair.sh /usr/local/bin/orca-pair
