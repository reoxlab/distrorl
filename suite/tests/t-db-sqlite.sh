#!/usr/bin/env bash
# DistroRL t-db-sqlite.sh: base de datos pequena con python3 stdlib (sqlite3).
# Imprime un fragmento JSON a stdout.
DIR="$(cd "$(dirname "$0")/.." && pwd)"
if ! command -v python3 >/dev/null 2>&1; then
    echo '{"id": "db-sqlite", "unit": "s", "higher_is_better": false, "value": null, "status": "missing", "detail": {"reason": "python3 no instalado"}}'
    exit 0
fi
rm -f /tmp/distrorl-sqlite.db
OUT=$(python3 "$DIR/tests/db-sqlite.py" /tmp/distrorl-sqlite.db 2>/tmp/distrorl-sqlite.err)
RC=$?
rm -f /tmp/distrorl-sqlite.db
if [ $RC -ne 0 ] || [ -z "$OUT" ]; then
    echo '{"id": "db-sqlite", "unit": "s", "higher_is_better": false, "value": null, "status": "invalid", "detail": {"reason": "db-sqlite.py fallo o el checksum no coincidio"}}'
    exit 0
fi
echo "$OUT" | python3 -c "
import json, sys
d = json.load(sys.stdin)
print(json.dumps({'id': 'db-sqlite', 'unit': 's', 'higher_is_better': False,
      'value': d['seconds'], 'status': 'ok',
      'detail': {'rows': d['rows'], 'checksum_ok': d['checksum_ok']}}))
"
