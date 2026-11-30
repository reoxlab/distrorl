#!/usr/bin/env bash
# DistroRL t-cpu-openssl.sh: cifrado AES-256-GCM, bloque de 16 kB.
# Imprime un fragmento JSON a stdout.
if ! command -v openssl >/dev/null 2>&1; then
    echo '{"id": "cpu-openssl", "unit": "MB/s", "higher_is_better": true, "value": null, "status": "missing", "detail": {"reason": "openssl no instalado"}}'
    exit 0
fi
OUT=$(openssl speed -elapsed -evp aes-256-gcm 2>&1)
echo "$OUT" > /tmp/distrorl-openssl.log
# Linea: "AES-256-GCM  1234.56k  ..." ; ultima columna = bloque 16384 bytes.
# Los numeros estan en miles de bytes/s; 1000 kB/s = 1 MB/s.
VAL=$(echo "$OUT" | awk '/^[Aa][Ee][Ss]-256-[Gg][Cc][Mm]/ {print $NF}' | sed 's/k$//')
if [ -z "$VAL" ]; then
    echo '{"id": "cpu-openssl", "unit": "MB/s", "higher_is_better": true, "value": null, "status": "invalid", "detail": {"reason": "no se pudo parsear openssl speed"}}'
    exit 0
fi
MB=$(python3 -c "print(round($VAL / 1000.0, 2))")
echo "{\"id\": \"cpu-openssl\", \"unit\": \"MB/s\", \"higher_is_better\": true, \"value\": $MB, \"status\": \"ok\", \"detail\": {\"cipher\": \"aes-256-gcm\", \"block_bytes\": 16384, \"kb_s\": $VAL}}"
