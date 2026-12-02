# イメージに入れるファイルがある kit だけ残す。宣言だけの kit では、このファイルを消す。
# descriptor の build: は使わず、このファイルに書く (ファイルがあれば build が走る kit だと一目で分かるように)。
# FROM scratch にして、入れるファイルだけを COPY する。
# hook から呼ぶスクリプトは /usr/local/lib/sbx-kits/<name>/ に置く
FROM scratch
COPY <file> /usr/local/lib/sbx-kits/<name>/<file>
