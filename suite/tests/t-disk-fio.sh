#!/usr/bin/env bash
# DistroRL t-disk-fio.sh: fio, fichero fijo de 1 GiB, direct=1.
# Uso: t-disk-fio.sh <seq-read|seq-write|rand-read|rand-write>
# Imprime un fragmento JSON a stdout.
KIND="${1:-seq-read}"
DIR="$(cd "$(dirname "$0")/.." && pwd)"
case "$KIND" in
    seq-read)   ID="disk-seq-read";  RW="read";  BS="1M"; IODEPTH=8;  UNIT="MiB/s"; HIB=true;  FIELD="bw" ;;
    seq-write)  ID="disk-seq-write"; RW="write"; BS="1M"; IODEPTH=8;  UNIT="MiB/s"; HIB=true;  FIELD="bw" ;;
    rand-read)  ID="disk-rand-read-4k";  RW="randread";  BS="4k"; IODEPTH=32; UNIT="IOPS"; HIB=true; FIELD="iops" ;;
    rand-write) ID="disk-rand-write-4k"; RW="randwrite"; BS="4k"; IODEPTH=32; UNIT="IOPS"; HIB=true; FIELD="iops" ;;
    *) echo "kind desconocido: $KIND" >&2; exit 2 ;;
esac
if ! command -v fio >/dev/null 2>&1; then
    echo "{\"id\": \"$ID\", \"unit\": \"$UNIT\", \"higher_is_better\": $HIB, \"value\": null, \"status\": \"missing\", \"detail\": {\"reason\": \"fio no instalado\"}}"
    exit 0
fi
WORK="$DIR/build/fio-testfile"
rm -f "$WORK"
fio --name="$ID" --rw="$RW" --bs="$BS" --size=1G --direct=1 --numjobs=1 \
    --ioengine=libaio --iodepth="$IODEPTH" --filename="$WORK" \
    --output-format=json --output="/tmp/distrorl-fio-$KIND.json" >/dev/null 2>&1
rm -f "$WORK"
if [ ! -s "/tmp/distrorl-fio-$KIND.json" ]; then
    echo "{\"id\": \"$ID\", \"unit\": \"$UNIT\", \"higher_is_better\": $HIB, \"value\": null, \"status\": \"invalid\", \"detail\": {\"reason\": \"fio no produjo JSON\"}}"
    exit 0
fi
VAL=$(python3 -c "
import json
d = json.load(open('/tmp/distrorl-fio-$KIND.json'))
job = d['jobs'][0]
key = 'read' if '$RW' in ('read', 'randread') else 'write'
v = job[key]['$FIELD']
print(round(v / 1024.0, 2) if '$FIELD' == 'bw' else round(v, 2))
" 2>/dev/null)
if [ -z "$VAL" ]; then
    echo "{\"id\": \"$ID\", \"unit\": \"$UNIT\", \"higher_is_better\": $HIB, \"value\": null, \"status\": \"invalid\", \"detail\": {\"reason\": \"no se pudo parsear el JSON de fio\"}}"
    exit 0
fi
echo "{\"id\": \"$ID\", \"unit\": \"$UNIT\", \"higher_is_better\": $HIB, \"value\": $VAL, \"status\": \"ok\", \"detail\": {\"rw\": \"$RW\", \"bs\": \"$BS\", \"size\": \"1G\", \"iodepth\": $IODEPTH, \"direct\": 1}}"
